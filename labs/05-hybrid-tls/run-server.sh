#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
GROUP="${GROUP:-X25519MLKEM768}"
echo "Starting TLS 1.3 server on 127.0.0.1:8443 using group $GROUP"
openssl s_server -accept 127.0.0.1:8443 -tls1_3 \
  -groups "$GROUP" -cert outputs/tls/server.crt -key outputs/tls/server.key \
  -www -state
