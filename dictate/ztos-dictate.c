/* ztos-dictate: speech from the microphone to text, for the dictation key of the ztOS keyboard.
 *
 * Writes lines to standard output: "P text" for words that may still change, "C text" for final ones.
 * SIGTERM or SIGINT stops the recording, the rest of the text follows, then the program exits.
 * The language to listen for is the first word of ~/.config/ztos-dictate (Settings writes that file), else of
 * /etc/ztos-dictate.conf. Its model is the file in /usr/local/share/ztos-dictate named after it, as in id-ms.tzf.
 * The recognizer is tinyasr (https://github.com/dkaraush/tinyasr), linked in, so this program is under the
 * same license.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later */
#define _GNU_SOURCE
#include <dirent.h>
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include "tinyasr.h"

#define CONF "/etc/ztos-dictate.conf"
#define MODELS "/usr/local/share/ztos-dictate"
#define VAD MODELS "/silero_vad.onnx"
#define MAX_SECONDS 300 /* a forgotten microphone does not stay on */

static pid_t recorder;

static void stop(int sig) {
    (void)sig;
    if (recorder > 0) kill(recorder, SIGTERM); /* the end of its output ends the loop in main */
}

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}

/* Appends the JSON string that starts after the quote at p to out, a space before it unless join. The end of it. */
static const char *take(const char *p, char *out, size_t size, int join) {
    size_t n = strlen(out);
    if (n && !join && n + 1 < size) out[n++] = ' ';
    for (; *p && *p != '"'; p++) {
        unsigned c = (unsigned char)*p;
        if (c == '\\' && p[1]) {
            c = (unsigned char)*++p;
            if (c == 'n' || c == 't' || c == 'r') c = ' ';
            else if (c == 'u') {
                c = 0;
                sscanf(p + 1, "%4x", &c);
                p += 4;
                if (c >= 0xd800 && c < 0xdc00 && p[1] == '\\' && p[2] == 'u') { /* a pair */
                    unsigned low = 0;
                    sscanf(p + 3, "%4x", &low);
                    p += 6;
                    c = 0x10000 + ((c - 0xd800) << 10) + (low - 0xdc00);
                }
                if (n + 5 >= size) break;
                if (c < 0x80) out[n++] = c;
                else if (c < 0x800) { out[n++] = 0xc0 | c >> 6; out[n++] = 0x80 | (c & 63); }
                else if (c < 0x10000) { out[n++] = 0xe0 | c >> 12; out[n++] = 0x80 | (c >> 6 & 63); out[n++] = 0x80 | (c & 63); }
                else { out[n++] = 0xf0 | c >> 18; out[n++] = 0x80 | (c >> 12 & 63); out[n++] = 0x80 | (c >> 6 & 63); out[n++] = 0x80 | (c & 63); }
                continue;
            }
        }
        if (n + 1 < size) out[n++] = c;
    }
    out[n] = 0;
    return p;
}

/* The events of one push: [{"type":"commit","words":[{"text":"Halo,",...},...]},{"type":"partial","open":[...],"tail":[...]},...] */
static void events(const char *json) {
    static char text[4000];
    /* Silence makes the recognizer invent a sentence ("Terima kasih." in Indonesian, also from pure zeros).
     * Real speech shows as a partial first, and the partial after its commits is empty. So commits count only
     * while the last partial had words.
     * ponytail: a word spoken and stopped inside one chunk is lost too, compare audio levels if that matters */
    static int heard;
    int open = 1; /* 0: these events end with a commit and bring no partial after it */
    for (const char *e = json ? strstr(json, "{\"type\":\"") : NULL; e;) {
        const char *type = e + 9, *next = strstr(type, "{\"type\":\"");
        char kind = !strncmp(type, "commit\"", 7) ? 'C' : !strncmp(type, "partial\"", 8) ? 'P' : 0;
        text[0] = 0;
        for (const char *w = type; kind && (w = strstr(w, "\"text\":\"")) && (!next || w < next);) {
            const char *end = take(w + 8, text, sizeof text, 0);
            w = end;
        }
        if (kind == 'P') heard = text[0] != 0, open = 1;
        if (kind == 'C' && !heard) kind = 0;
        if (kind == 'C') open = 0;
        if (kind) printf("%c %s\n", kind, text);
        e = next;
    }
    if (!open) heard = 0;
    fflush(stdout);
}

int main(void) {
    char lang[32] = "", model[512] = "", err[512] = "", own[512];
    snprintf(own, sizeof own, "%s/.config/ztos-dictate", getenv("HOME") ? getenv("HOME") : "");
    FILE *conf = fopen(own, "r");
    if (!conf) conf = fopen(CONF, "r");
    if (!conf || fscanf(conf, "%31s", lang) != 1) {
        fprintf(stderr, "ztos-dictate: %s needs a language code\n", CONF);
        return 2;
    }
    fclose(conf);
    DIR *dir = opendir(MODELS);
    for (struct dirent *e; dir && !model[0] && (e = readdir(dir));) { /* id is in id-ms.tzf */
        char name[256], *dot = strstr(e->d_name, ".tzf"), *save;
        if (!dot || dot[4]) continue;
        snprintf(name, sizeof name, "%.*s", (int)(dot - e->d_name), e->d_name);
        for (char *l = strtok_r(name, "-", &save); l; l = strtok_r(NULL, "-", &save)) {
            if (!strcmp(l, lang)) snprintf(model, sizeof model, "%s/%s", MODELS, e->d_name);
        }
    }
    if (dir) closedir(dir);
    if (!model[0]) { fprintf(stderr, "ztos-dictate: no model for the language %s in %s\n", lang, MODELS); return 2; }
    /* The recorder starts before the model loads: that takes a second and the pipe keeps the sound meanwhile */
    int fds[2];
    if (pipe(fds) < 0) return 1;
    struct sigaction sa = { .sa_handler = stop };
    sigaction(SIGTERM, &sa, NULL);
    sigaction(SIGINT, &sa, NULL);
    recorder = fork();
    if (recorder == 0) {
        dup2(fds[1], STDOUT_FILENO);
        close(fds[0]);
        close(fds[1]);
        execlp("pw-record", "pw-record", "--rate", "16000", "--channels", "1", "--format", "s16", "--raw", "-", (char *)NULL);
        _exit(127);
    }
    close(fds[1]);
    if (recorder < 0) return 1;

    tinyasr_models *m = tinyasr_load_file(model, VAD, err, sizeof err);
    if (!m) { fprintf(stderr, "ztos-dictate: %s\n", err); stop(0); return 1; }
    tinyasr_set_threads(m, 2);
    /* greedy and low CPU: the full passes of the default took twice as long on a Cortex-A53 for the same text */
    tinyasr_session *s = tinyasr_session_new(m, lang, now, 1, 1, err, sizeof err);
    if (!s) { fprintf(stderr, "ztos-dictate: %s\n", err); stop(0); return 1; }


    size_t chunk = tinyasr_chunk_ms(m) * 16, total = 0;
    int16_t *in = malloc(chunk * sizeof *in);
    float *pcm = malloc(chunk * sizeof *pcm);
    for (;;) {
        size_t got = 0; /* whole chunks: a short read is not the end */
        ssize_t n;
        while (got < chunk * sizeof *in && (n = read(fds[0], (char *)in + got, chunk * sizeof *in - got)) != 0) {
            if (n > 0) got += n;
            else if (errno != EINTR) break;
        }
        size_t samples = got / sizeof *in;
        for (size_t i = 0; i < samples; i++) pcm[i] = in[i] / 32768.0f;
        if (samples) events(tinyasr_session_push(s, pcm, samples));
        total += samples;
        if (total > MAX_SECONDS * 16000) stop(0);
        if (got < chunk * sizeof *in) break;
    }
    events(tinyasr_session_finish(s));
    waitpid(recorder, NULL, 0);
    return 0;
}
