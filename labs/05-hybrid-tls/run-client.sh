#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
GROUP="${GROUP:-X25519MLKEM768}"
echo "Connecting with TLS 1.3 and requested group $GROUP"
openssl s_client -connect 127.0.0.1:8443 -tls1_3 \
  -groups "$GROUP" -CAfile outputs/tls/server.crt -verify_return_error \
  -brief </dev/null
