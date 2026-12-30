#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p outputs/mlkem
ALG="${1:-all}"
if ! openssl version | grep -Eq 'OpenSSL 3\.[5-9]|OpenSSL [4-9]\.'; then
  echo "This lab requires OpenSSL 3.5 or later." >&2
  exit 1
fi
run_one() {
  local name="$1" dir="outputs/mlkem/$1"
  mkdir -p "$dir"
  echo
  echo "=== $name ==="
  openssl genpkey -algorithm "$name" -out "$dir/private.pem"
  openssl pkey -in "$dir/private.pem" -pubout -out "$dir/public.pem"

  echo "Encapsulation:"
  /usr/bin/time -p openssl pkeyutl -encap -pubin -inkey "$dir/public.pem" \
    -out "$dir/ciphertext.bin" -secret "$dir/alice.secret" 2>"$dir/encap.time"
  cat "$dir/encap.time"

  echo "Decapsulation:"
  /usr/bin/time -p openssl pkeyutl -decap -inkey "$dir/private.pem" \
    -in "$dir/ciphertext.bin" -secret "$dir/bob.secret" 2>"$dir/decap.time"
  cat "$dir/decap.time"

  if cmp -s "$dir/alice.secret" "$dir/bob.secret"; then
    echo "PASS: encapsulated and decapsulated secrets match."
  else
    echo "FAIL: secrets do not match." >&2
    exit 1
  fi
  printf "Public key bytes: "; wc -c < "$dir/public.pem"
  printf "Ciphertext bytes: "; wc -c < "$dir/ciphertext.bin"
  printf "Shared secret bytes: "; wc -c < "$dir/alice.secret"

  # Flip one bit in the ciphertext and decapsulate the altered value.
  cp "$dir/ciphertext.bin" "$dir/ciphertext.modified.bin"
  python3 - "$dir/ciphertext.modified.bin" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
data = bytearray(p.read_bytes())
if not data:
    raise SystemExit("Ciphertext unexpectedly empty")
data[0] ^= 0x01
p.write_bytes(data)
PY
  openssl pkeyutl -decap -inkey "$dir/private.pem" \
    -in "$dir/ciphertext.modified.bin" -secret "$dir/modified.secret"
  if cmp -s "$dir/alice.secret" "$dir/modified.secret"; then
    echo "WARNING: modified ciphertext produced the same secret (unexpected for this test)."
  else
    echo "Expected observation: modified ciphertext did not reproduce the original secret."
  fi
  echo "Note: do not infer ciphertext validity from an application-visible error; ML-KEM uses implicit rejection."
}
case "$ALG" in
  all) for a in ML-KEM-512 ML-KEM-768 ML-KEM-1024; do run_one "$a"; done ;;
  ML-KEM-512|ML-KEM-768|ML-KEM-1024) run_one "$ALG" ;;
  *) echo "Usage: $0 [all|ML-KEM-512|ML-KEM-768|ML-KEM-1024]" >&2; exit 2 ;;
esac
