#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p outputs/signatures
printf 'Hello PQC\n' > outputs/signatures/message.txt
printf 'Hello altered PQC\n' > outputs/signatures/message.modified.txt

sign_and_test() {
  local alg="$1" key="$2" pub="$3" sig="$4" dir="outputs/signatures"
  echo
  echo "=== $alg ==="
  openssl genpkey -algorithm "$alg" -out "$dir/$key"
  openssl pkey -in "$dir/$key" -pubout -out "$dir/$pub"

  /usr/bin/time -p openssl pkeyutl -sign -inkey "$dir/$key" \
    -in "$dir/message.txt" -out "$dir/$sig" 2>"$dir/$alg.sign.time"
  cat "$dir/$alg.sign.time"
  /usr/bin/time -p openssl pkeyutl -verify -pubin -inkey "$dir/$pub" \
    -in "$dir/message.txt" -sigfile "$dir/$sig" 2>"$dir/$alg.verify.time"
  cat "$dir/$alg.verify.time"

  echo "Public key file bytes: $(wc -c < "$dir/$pub")"
  echo "Signature bytes: $(wc -c < "$dir/$sig")"

  if openssl pkeyutl -verify -pubin -inkey "$dir/$pub" \
      -in "$dir/message.modified.txt" -sigfile "$dir/$sig" >/dev/null 2>&1; then
    echo "ERROR: modified message unexpectedly verified." >&2
    exit 1
  else
    echo "PASS: modified message rejected."
  fi
}
sign_and_test ML-DSA-65 mldsa.pem mldsa.pub.pem mldsa.sig
sign_and_test SLH-DSA-SHA2-128s slhdsa.pem slhdsa.pub.pem slhdsa.sig
sign_and_test ED25519 ed25519.pem ed25519.pub.pem ed25519.sig
