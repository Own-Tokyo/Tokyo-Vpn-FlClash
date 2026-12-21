#!/usr/bin/env bash
# Writes the release keystore and signing properties from secrets. Run with:  bash tools/setup_signing.sh
# Needs KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD in the environment.
# The key never goes into git: android/app/keystore.jks and android/local.properties are git-ignored.
set -euo pipefail
cd "$(dirname "$0")/.."
for v in KEYSTORE_BASE64 KEYSTORE_PASSWORD KEY_ALIAS KEY_PASSWORD; do
  if [ -z "${!v:-}" ]; then echo "Secret/variable $v is empty or missing." >&2; exit 1; fi
done
jks=android/app/keystore.jks
clean="$(printf '%s' "$KEYSTORE_BASE64" | tr -d ' \t\r\n')"   # spaces and line breaks in the secret are fine
if ! printf '%s' "$clean" | base64 --decode > "$jks" 2>/dev/null || [ ! -s "$jks" ]; then
  py=""; for c in python3 python; do command -v "$c" >/dev/null 2>&1 && { py="$c"; break; }; done
  [ -n "$py" ] || { echo "base64 failed and python is missing" >&2; exit 1; }
  CLEAN="$clean" OUT="$jks" "$py" - <<'PY' || { echo "KEYSTORE_BASE64 is not valid base64." >&2; exit 1; }
import base64, os
s = os.environ["CLEAN"]; s += "=" * (-len(s) % 4)
open(os.environ["OUT"], "wb").write(base64.b64decode(s))
PY
fi
[ -s "$jks" ] || { echo "The decoded keystore is empty." >&2; exit 1; }
if command -v keytool >/dev/null 2>&1; then
  if ! keytool -list -keystore "$jks" -alias "$KEY_ALIAS" -storepass:env KEYSTORE_PASSWORD >/dev/null 2>&1; then
    echo "keytool could not open the keystore with this password and alias." >&2
    echo "Check KEYSTORE_PASSWORD and KEY_ALIAS, and that KEYSTORE_BASE64 is the whole .jks file." >&2
    exit 1
  fi
fi
esc() { local s="$1"; printf '%s' "${s//\\/\\\\}"; }   # .properties: a backslash must be doubled
{
  printf 'keyAlias=%s\n' "$(esc "$KEY_ALIAS")"
  printf 'storePassword=%s\n' "$(esc "$KEYSTORE_PASSWORD")"
  printf 'keyPassword=%s\n' "$(esc "$KEY_PASSWORD")"
} >> android/local.properties
chmod 600 "$jks" android/local.properties 2>/dev/null || true
echo "Signing key ready."
