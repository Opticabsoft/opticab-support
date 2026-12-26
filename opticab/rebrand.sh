#!/usr/bin/env bash
# Aplica numele, logo-ul si serverul ClarSoft Support peste sursa RustDesk (AGPL-3.0).
# Rulat automat de .github/workflows/opticab-build.yml dupa checkout.
# Variabile: OPTICAB_SERVER (IP sau domeniu), OPTICAB_KEY (cheia publica a serverului).
set -euo pipefail

APP_NAME="ClarSoftSupport"          # nume intern (fara spatii: e folosit la serviciu, foldere, link-uri)
DISPLAY_NAME="ClarSoft Support"     # nume afisat in proprietatile .exe
SERVER="${OPTICAB_SERVER:?Lipseste variabila OPTICAB_SERVER}"
KEY="${OPTICAB_KEY:?Lipseste variabila OPTICAB_KEY}"

cd "$(dirname "$0")/.."
A=opticab/assets
CFG=libs/hbb_common/src/config.rs

# 1. Nume, server si cheie (valorile trec prin variabile de mediu, ca / sau + din cheie sa nu strice regex-ul)
export APP_NAME DISPLAY_NAME SERVER KEY
perl -pi -e 's{(APP_NAME: RwLock<String> = RwLock::new\(")RustDesk("\.to_owned\(\)\))}{$1$ENV{APP_NAME}$2}' "$CFG"
perl -pi -e 's{^pub const RENDEZVOUS_SERVERS: .*$}{pub const RENDEZVOUS_SERVERS: &[&str] = &["$ENV{SERVER}"];}' "$CFG"
perl -pi -e 's{^pub const RS_PUB_KEY: .*$}{pub const RS_PUB_KEY: &str = "$ENV{KEY}";}' "$CFG"

grep -qF "RwLock::new(\"$APP_NAME\".to_owned())" "$CFG"             || { echo "EROARE: APP_NAME"; exit 1; }
grep -qF "RENDEZVOUS_SERVERS: &[&str] = &[\"$SERVER\"];" "$CFG"     || { echo "EROARE: server"; exit 1; }
grep -qF "RS_PUB_KEY: &str = \"$KEY\";" "$CFG"                      || { echo "EROARE: cheie"; exit 1; }

# 2. Fereastra si proprietatile .exe pe Windows
perl -pi -e 's{L"RustDesk"}{L"$ENV{APP_NAME}"}' flutter/windows/runner/main.cpp
perl -pi -e 's{"RustDesk Remote Desktop"}{"$ENV{DISPLAY_NAME}"}; s{(VALUE "ProductName", )"RustDesk"}{$1"$ENV{DISPLAY_NAME}"}' flutter/windows/runner/Runner.rc
grep -qF "\"ProductName\", \"$DISPLAY_NAME\"" flutter/windows/runner/Runner.rc || { echo "EROARE: Runner.rc"; exit 1; }

# 3. Iconite si logo
cp "$A/icon.ico" res/icon.ico
cp "$A/icon.ico" res/tray-icon.ico
cp "$A/icon.ico" flutter/windows/runner/resources/app_icon.ico
cp "$A/icon-512.png" res/icon.png
cp "$A/icon-128.png" res/128x128.png
cp "$A/icon-256.png" res/128x128@2x.png
cp "$A/icon-64.png"  res/64x64.png
cp "$A/icon-32.png"  res/32x32.png
cp "$A/icon-512.png" flutter/assets/icon.png
cp "$A/icon.svg" flutter/assets/icon.svg
cp "$A/icon.svg" res/icon.svg 2>/dev/null || true
cp "$A/logo.png" flutter/assets/logo.png

# 4. Interfata fara "RustDesk" vizibil
python3 opticab/patch_ui.py

echo "ClarSoft Support: branding aplicat (server $SERVER)."
