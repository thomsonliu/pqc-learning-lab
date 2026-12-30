#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p outputs/tls
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout outputs/tls/server.key -out outputs/tls/server.crt \
  -days 2 -subj "/CN=localhost"
echo "Created short-lived lab certificate in outputs/tls/."
