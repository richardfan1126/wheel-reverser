#!/bin/bash
# Creates a self-signed code-signing certificate in the login keychain, so that
# macOS recognises rebuilt copies of the app as the same app.
set -euo pipefail

identity="Wheel Reverser Local Signing"

if security find-identity -p codesigning | grep -qF "\"$identity\""; then
    echo "Signing certificate already exists. Nothing to do."
    exit 0
fi

umask 077
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cat > "$work/cert.conf" <<CONF
[req]
distinguished_name = subject
x509_extensions = extensions
prompt = no
[subject]
CN = $identity
[extensions]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CONF

# The system LibreSSL writes a PKCS#12 format that the keychain can import.
openssl=/usr/bin/openssl
"$openssl" req -x509 -newkey rsa:2048 -nodes -sha256 -days 3650 \
    -config "$work/cert.conf" -keyout "$work/key.pem" -out "$work/cert.pem" 2>/dev/null
"$openssl" rand -hex 16 > "$work/password"
"$openssl" pkcs12 -export -name "$identity" -inkey "$work/key.pem" -in "$work/cert.pem" \
    -out "$work/identity.p12" -passout "file:$work/password"

# Only codesign may use the key without asking.
security import "$work/identity.p12" -k "$HOME/Library/Keychains/login.keychain-db" \
    -P "$(cat "$work/password")" -T /usr/bin/codesign
echo "Created signing certificate \"$identity\"."
