#!/usr/bin/env bash
set -euo pipefail
openssl list -kem-algorithms
echo
echo "OpenSSL version:"
openssl version -a
