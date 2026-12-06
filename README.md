# File Manager

A launcher for Android's built-in file manager (DocumentsUI) on the Lenovo Yoga
Tab Plus.

## Install
1. Copy `APK/File Manager.apk` to the tablet.
2. Open it and allow "Install unknown apps" for the app you opened it with.
3. Tap the **File Manager** icon in the app drawer.

## How it works
The launcher targets the Google and AOSP system variants of DocumentsUI. It
tries to open internal storage, then falls back to launching the same system
app directly. If DocumentsUI is unavailable, the launcher shows a short message.

## Build (no Gradle needed)
On Windows, run `zbuduj.bat`. The app source is in `android/app/` and the signed APK is written to `APK/`.

To build in Git Bash directly, use JDK 17 and Android SDK `platforms;android-34` and
`build-tools;34.0.0`. The script uses the neighboring `Tools` directory when
available. You can also set `JAVA_HOME` and `ANDROID_SDK`.

```bash
bash ./build.sh
```

The build prompts for the keystore password. To automate signing, supply
`APK_KEYSTORE_PASSWORD` as an environment variable. Keep the existing
`release.keystore` to sign updates for an installed copy.
