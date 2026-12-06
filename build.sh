#!/usr/bin/env bash
# Builds a signed APK without Gradle: aapt2 -> javac -> d8 -> zipalign -> apksigner.
# Override JAVA_HOME and ANDROID_SDK if your tools live elsewhere.
set -euo pipefail
cd "$(dirname "$0")"

TOOLS_DIR="$HOME/tools"
if [[ -d ../Tools/android-sdk ]]; then
  TOOLS_DIR="$(cd ../Tools && pwd -P)"
fi
JAVA_HOME="${JAVA_HOME:-$TOOLS_DIR/jdk-17.0.21.1+2}"
ANDROID_SDK="${ANDROID_SDK:-$TOOLS_DIR/android-sdk}"
BT="$ANDROID_SDK/build-tools/34.0.0"
ANDROID_JAR="$ANDROID_SDK/platforms/android-34/android.jar"
export JAVA_HOME PATH="$JAVA_HOME/bin:$PATH"

SRC=android/app/src/main
OUT=APK
APK_NAME="File Manager.apk"
KEYSTORE=release.keystore

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
STAGING="$(mktemp -d "$OUT/.build.XXXXXXXX")"
trap 'rm -rf -- "$STAGING"' EXIT
mkdir -p "$STAGING"/{res,gen,classes,dex}

keytool_password=()
apksigner_password=()
if [[ -n "${APK_KEYSTORE_PASSWORD:-}" ]]; then
  keytool_password=(-storepass:env APK_KEYSTORE_PASSWORD)
  apksigner_password=(--ks-pass env:APK_KEYSTORE_PASSWORD)
fi

echo "==> Compiling resources"
"$BT/aapt2" compile --dir "$SRC/res" -o "$STAGING/res/res.zip"
"$BT/aapt2" link -o "$STAGING/unsigned.apk" -I "$ANDROID_JAR" \
  --manifest "$SRC/AndroidManifest.xml" --java "$STAGING/gen" "$STAGING/res/res.zip"

echo "==> Compiling Java"
mapfile -t sources < <(find "$SRC/java" "$STAGING/gen" -name '*.java')
javac -source 11 -target 11 -encoding UTF-8 -Xlint:-options \
  -classpath "$ANDROID_JAR" -d "$STAGING/classes" "${sources[@]}"

echo "==> Dexing"
mapfile -t classes < <(find "$STAGING/classes" -name '*.class')
"$BT/d8.bat" --release --min-api 26 --lib "$ANDROID_JAR" --output "$STAGING/dex" "${classes[@]}"
(cd "$STAGING/dex" && jar uf ../unsigned.apk classes.dex)

echo "==> Aligning & signing"
if [ ! -f "$KEYSTORE" ]; then
  if [[ -f "$OUT/$APK_NAME" || -f "$OUT/Lenovo_Yoga_Tab_Plus_File_Manager.apk" ]]; then
    echo "Restore $KEYSTORE so the APK can be signed as an update." >&2
    exit 1
  fi
  keytool -genkeypair -keystore "$STAGING/$KEYSTORE" -alias app -keyalg RSA -keysize 2048 \
    -validity 10000 -dname "CN=File Manager" "${keytool_password[@]}"
  mv -n -- "$STAGING/$KEYSTORE" "$KEYSTORE"
fi
"$BT/zipalign.exe" -f -p 4 "$STAGING/unsigned.apk" "$STAGING/aligned.apk"
"$BT/apksigner.bat" sign --ks "$KEYSTORE" --ks-key-alias app "${apksigner_password[@]}" \
  --v4-signing-enabled false --out "$STAGING/$APK_NAME" "$STAGING/aligned.apk"
"$BT/apksigner.bat" verify "$STAGING/$APK_NAME"
mv -f -- "$STAGING/$APK_NAME" "$OUT/$APK_NAME"

echo "==> Done: APK/$APK_NAME"
