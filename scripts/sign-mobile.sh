#!/usr/bin/env bash
# The only signing step. Absolute paths are scoped to a disposable runner.
set -euo pipefail
umask 077
: "${MOBILE_CERT:?Exécuter Configurer.cmd sur Windows puis relancer les tâches échouées}"
: "${MOBILE_KEY:?Clé de signature mobile absente}"
: "${MOBILE_PASSWORD:?Mot de passe mobile absent}"
key=$(mktemp "$RUNNER_TEMP/dragon-mobile-XXXXXX")
trap 'rm -f -- "$key"' EXIT
[[ "$MOBILE_CERT" =~ ^[[:xdigit:]]{64}$ ]]
[[ "${MOBILE_CERT,,}" != 185cdd72134a803e27bb8ac74d582b0c2eba2e8ff259e4bee9189caf0c89a91a ]]
printf '%s' "$MOBILE_KEY" | base64 --decode >"$key"
unset MOBILE_KEY
alias_name=dragon-stream-mobile
actual=$(keytool -exportcert -storetype PKCS12 -alias "$alias_name" -storepass:env MOBILE_PASSWORD -keystore "$key" | sha256sum | cut -d' ' -f1)
test "$actual" = "${MOBILE_CERT,,}"
tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
input=DragonStream-Mobile-0.2.0.unsigned
output=DragonStream-Mobile-0.2.0.apk
if "$tools/apksigner" verify "$input" >/dev/null 2>&1; then echo 'Signature préexistante'; exit 1; fi
"$tools/aapt" dump badging "$input" > "$RUNNER_TEMP/metadata"
head -1 "$RUNNER_TEMP/metadata"
grep -q "^package: name='fr.floxiby.dragonstream.phone' versionCode='20' versionName='0.2.0'" "$RUNNER_TEMP/metadata"
grep -q "application-label:'Dragon Stream Mobile'" "$RUNNER_TEMP/metadata"
code=$(sed -n "1s/.*versionCode='\([0-9]*\)'.*/\1/p" "$RUNNER_TEMP/metadata")
test "$code" -gt 19
if [[ -n "${LAST_CODE:-}" ]]; then test "$code" -gt "$LAST_CODE"; fi
"$tools/apksigner" sign --ks "$key" --ks-key-alias "$alias_name" --ks-pass env:MOBILE_PASSWORD --key-pass env:MOBILE_PASSWORD --out "$output" "$input"
unset MOBILE_PASSWORD
"$tools/apksigner" verify --verbose --print-certs "$output" > "$RUNNER_TEMP/cert"
head -15 "$RUNNER_TEMP/cert"
grep -qx "Number of signers: 1" "$RUNNER_TEMP/cert"
test "$(awk '/certificate SHA-256 digest:/ {print $NF}' "$RUNNER_TEMP/cert" | sort -u)" = "$actual"
echo "$actual" > DragonStream-Mobile-0.2.0.cert-sha256
sha256sum "$output" > DragonStream-Mobile-0.2.0.apk.sha256
