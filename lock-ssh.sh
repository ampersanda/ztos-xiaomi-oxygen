set -eu
grep -qE '^Include /etc/ssh/sshd_config.d/\*.conf' /etc/ssh/sshd_config || { echo "no Include line"; exit 1; }
test -s /home/alarm/.ssh/authorized_keys
printf '%s\n' '# keys only' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' 'PermitRootLogin no' > /etc/ssh/sshd_config.d/00-keys-only.conf
sshd -t || { rm /etc/ssh/sshd_config.d/00-keys-only.conf; echo "bad config, undone"; exit 1; }
systemctl reload sshd
sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin|pubkeyauthentication)'
