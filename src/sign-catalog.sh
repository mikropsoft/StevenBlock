#!/bin/sh
set -e
cd "$(dirname "$0")/.."
key=${1:?Usage: sh src/sign-catalog.sh <private-key.pem>}
pub=$(mktemp)
trap 'rm -f "$pub"' EXIT
openssl dgst -sha256 -sign "$key" -out catalog.sig catalog.txt
openssl ec -in "$key" -pubout -out "$pub" 2>/dev/null
openssl dgst -sha256 -verify "$pub" -signature catalog.sig catalog.txt
echo "catalog.sig is ready for catalog revision $(sed -n '1s/^catalog|\([0-9]*\)|.*/\1/p' catalog.txt)"
