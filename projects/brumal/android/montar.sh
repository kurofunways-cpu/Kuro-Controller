#!/usr/bin/env bash
# Monta o APK a partir de dist/brumal.html. Uso: android/montar.sh saida.apk [chave.jks senha]
# Ferramentas (Ubuntu): apt install aapt zipalign apksigner dalvik-exchange libandroid-23-java default-jdk
set -euo pipefail
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS
cd "$(dirname "$0")/.."
OUT="$(realpath -m "${1:-dist/brumal.apk}")"; KS="${2:-}"; SENHA="${3:-}"
V="$(node -p "require('./package.json').version")"; IFS=. read -r a b c <<<"$V"; COD=$((a * 10000 + b * 100 + c))
JAR="${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}"; T="$(mktemp -d)"; mkdir -p "$T/cls" "$T/assets" "$T/gen"
cp dist/brumal.html "$T/assets/index.html"
aapt package -f -m -J "$T/gen" -M android/AndroidManifest.xml -S android/res -A "$T/assets" -I "$JAR" --min-sdk-version 24 --target-sdk-version 34 --version-code "$COD" --version-name "$V" -F "$T/a.apk"
# classe que só existe a partir do Android 8: entra na compilação, não no APK
mkdir -p "$T/stub/android/webkit" "$T/stubc"; echo 'package android.webkit; public abstract class RenderProcessGoneDetail { public abstract boolean didCrash(); }' > "$T/stub/android/webkit/RenderProcessGoneDetail.java"
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -d "$T/stubc" "$T/stub/android/webkit/RenderProcessGoneDetail.java" 2>/dev/null
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -cp "$T/stubc" -d "$T/cls" $(find android/java "$T/gen" -name '*.java') 2>&1 | grep -v 'warning\|^Picked' || true
dalvik-exchange --dex --min-sdk-version=24 --output="$T/classes.dex" "$T/cls"
(cd "$T" && aapt add a.apk classes.dex >/dev/null)
mkdir -p "$(dirname "$OUT")"; zipalign -f -p 4 "$T/a.apk" "$OUT"
if [ -z "$KS" ]; then KS="$T/teste.jks"; SENHA=teste123; keytool -genkeypair -keystore "$KS" -storepass "$SENHA" -keypass "$SENHA" -alias brumal -keyalg RSA -keysize 2048 -validity 3650 -dname "CN=Brumal teste" 2>/dev/null; fi
apksigner sign --ks "$KS" --ks-pass "pass:$SENHA" --min-sdk-version 24 "$OUT"; apksigner verify --min-sdk-version 24 "$OUT"; rm -rf "$T" "$OUT.idsig"
echo "APK $V pronto: $OUT ($(du -h "$OUT" | cut -f1))"
