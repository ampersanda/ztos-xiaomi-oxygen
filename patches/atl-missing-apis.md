# Android calls added to ATL

`atl-missing-apis.patch` adds Android calls that Gojek asks for at startup and that ATL build 48 does not have. The patch applies to ATL commit d658957d after the patches ztOS already applies.

| Class | Added |
|---|---|
| `android.view.ViewConfiguration` | `getMaximumDrawingCacheSize()` and the other missing getters |
| `android.graphics.ImageFormat` | the class |
| `android.media.AudioTrack` | `getMaxVolume()` and `getMinVolume()` |
| `android.os.Process` | `getUidForName()` and `getGidForName()` answer -1. Both were declared with no native code |
| `android.telephony.cdma.CdmaCellLocation` | the class, every value unknown |
| `android.text.TextUtils` | `getOffsetBefore()` and `getOffsetAfter()` |
| `android.text.AndroidCharacter` | the class, answered from `java.lang.Character` with coarse East Asian widths |

WhatsApp still opens with the patch. Gojek gets further and then stops in its device check. The check loads a native library that needs `__system_property_find_nth` from bionic and asks for `android.media.MediaDrm`, the Widevine device identity. Neither is faked here, so [#26](https://github.com/ampersanda/ztos-xiaomi-oxygen/issues/26) stays open.

The classes can also go into an installed `api-impl.jar` with no ATL build. Compile the changed files, turn them into a `classes.dex` with `d8`, rename the `classes.dex` in the jar to `classes2.dex` and add the new file as `classes.dex`. Then delete `~/.cache/art/arm64/*` so every app is compiled against the new jar.
