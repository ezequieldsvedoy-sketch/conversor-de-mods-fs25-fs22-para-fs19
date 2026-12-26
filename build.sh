#!/bin/sh
# Monta o APK do conversor. Uso: sh build.sh   (gera ConversorFS.apk nesta pasta)
# A senha da chave (chave.jks) vem da variável SENHA_CHAVE ou do arquivo chave.senha.
# Os dois ficam fora do Git (veja .gitignore).
set -e
cd "$(dirname "$0")"
[ -n "$SENHA_CHAVE" ] || SENHA_CHAVE=$(cat chave.senha 2>/dev/null) || true
[ -n "$SENHA_CHAVE" ] || { echo "Falta a senha da chave: crie o arquivo chave.senha ou rode SENHA_CHAVE=... sh build.sh" >&2; exit 1; }
export SENHA_CHAVE
SDK=/usr/lib/android-sdk/platforms/android-23/android.jar
mkdir -p assets
cp Conversor_FS25_FS22_e_FS19.html assets/index.html
rm -rf build && mkdir -p build/classes build/dex
[ -f chave.jks ] || keytool -genkeypair -keystore chave.jks -alias conversor -keyalg RSA -keysize 2048 \
  -validity 10000 -dname "CN=Conversor FS" -storepass:env SENHA_CHAVE -keypass:env SENHA_CHAVE >/dev/null 2>&1
aapt package -f -M AndroidManifest.xml -S res -A assets -I "$SDK" -F build/base.apk -0 arsc
javac -nowarn -source 8 -target 8 -bootclasspath "$SDK" -d build/classes src/com/conversorfs/app/*.java 2>&1 | grep -v 'warning\|^Note' || true
dalvik-exchange --dex --output=build/dex/classes.dex build/classes
(cd build/dex && aapt add ../base.apk classes.dex >/dev/null)
zipalign -f -p 4 build/base.apk build/aligned.apk
apksigner sign --ks chave.jks --ks-key-alias conversor --ks-pass env:SENHA_CHAVE --key-pass env:SENHA_CHAVE \
  --min-sdk-version 21 --out ConversorFS.apk build/aligned.apk
apksigner verify --min-sdk-version 21 ConversorFS.apk && echo "OK: ConversorFS.apk"
