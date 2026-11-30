#!/bin/bash
# Optional, run once per Mac: makes a "Clipboard Shelf Local Signing" certificate that build-app.sh signs with.
# Signed this way, macOS remembers the Accessibility permission when you rebuild the app.
# (Signed ad hoc, every build counts as a new app and the permission has to be given again.)
#
# The certificate only lives on this Mac, in its own small keychain. macOS asks for your login
# password once, to trust it for signing code. Nothing is sent anywhere.
# Usage: bash make-signing-cert.sh
set -euo pipefail

NAME="Clipboard Shelf Local Signing"
KEYCHAIN="$HOME/Library/Keychains/clipboard-shelf-signing.keychain-db"
DIR="$HOME/Library/Application Support/Clipboard Shelf/Signing"
PASSWORD_FILE="$DIR/keychain-password"

if [ -f "$KEYCHAIN" ] && [ -f "$PASSWORD_FILE" ] && security find-identity -v -p codesigning "$KEYCHAIN" | grep -q "$NAME" \
    && security list-keychains -d user | grep -q "clipboard-shelf-signing"; then
    echo "The signing certificate is already set up."
    exit 0
fi

if [ ! -f "$KEYCHAIN" ] || [ ! -f "$PASSWORD_FILE" ]; then
    rm -f "$KEYCHAIN"
    mkdir -p "$DIR"
    chmod 700 "$DIR"
    # A random password just for this keychain, kept where build-app.sh can read it
    /usr/bin/openssl rand -hex 16 | tr -d '\n' > "$PASSWORD_FILE"
    chmod 600 "$PASSWORD_FILE"
    PASSWORD=$(cat "$PASSWORD_FILE")
    security create-keychain -p "$PASSWORD" "$KEYCHAIN"
    security set-keychain-settings "$KEYCHAIN"     # never locks itself

    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    cat > "$TMP/cert.cnf" <<'CNF'
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = Clipboard Shelf Local Signing
[ext]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CNF
    /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$TMP/cert.cnf" \
        -keyout "$TMP/key.pem" -out "$TMP/cert.pem" 2>/dev/null
    /usr/bin/openssl pkcs12 -export -inkey "$TMP/key.pem" -in "$TMP/cert.pem" -name "$NAME" \
        -out "$TMP/identity.p12" -passout pass:"$PASSWORD"
    security import "$TMP/identity.p12" -k "$KEYCHAIN" -P "$PASSWORD" -T /usr/bin/codesign
    security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$PASSWORD" "$KEYCHAIN" >/dev/null
fi

PASSWORD=$(cat "$PASSWORD_FILE")
security unlock-keychain -p "$PASSWORD" "$KEYCHAIN"

# codesign only finds certificates in keychains on the search list, so add this one (keeping the others)
if ! security list-keychains -d user | grep -q "clipboard-shelf-signing"; then
    KEYCHAINS=()
    while IFS= read -r line; do
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line#\"}"
        line="${line%\"}"
        [ -n "$line" ] && KEYCHAINS+=("$line")
    done < <(security list-keychains -d user)
    security list-keychains -d user -s "${KEYCHAINS[@]}" "$KEYCHAIN"
fi
if ! security find-identity -v -p codesigning "$KEYCHAIN" | grep -q "$NAME"; then
    CERT=$(mktemp)
    security find-certificate -c "$NAME" -p "$KEYCHAIN" > "$CERT"
    echo "macOS will now ask for your login password, to trust this certificate for signing code only."
    security add-trusted-cert -r trustRoot -p codeSign -k "$KEYCHAIN" "$CERT"
    rm -f "$CERT"
fi
echo "Done. Run ./build-app.sh: from now on Accessibility stays on after rebuilding."
