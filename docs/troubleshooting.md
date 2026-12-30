# Troubleshooting

## `Unknown algorithm` or algorithm not listed

- Confirm `openssl version -a` reports OpenSSL 3.5+.
- Check `openssl list -kem-algorithms` and `openssl list -signature-algorithms`.
- Confirm the intended provider is installed and loaded.
- Multiple OpenSSL installations can coexist. Check `which openssl` (macOS/Linux) or `where.exe openssl` (Windows) and ensure the CLI and libraries come from the same installation.

## `pkeyutl` option or operation errors

OpenSSL command support can vary across builds. Check:
```bash
openssl pkeyutl -help
openssl genpkey -help
```
Use the OpenSSL 3.5 documentation for the exact command syntax supported by your build.

## TLS group not supported

- Confirm both client and server use the same OpenSSL build.
- Check supported groups and OpenSSL error output.
- Ensure TLS 1.3 is enabled.
- Update OpenSSL and Wireshark if necessary.
- Do not claim a hybrid handshake succeeded unless the negotiated group is confirmed.

## Wireshark does not decode the hybrid key share

A dissector may lag behind protocol or implementation updates. Update Wireshark and compare the capture with OpenSSL's handshake output. Absence of a decoded label is not proof that the group was not negotiated.

## Shell portability

The timing examples use `/usr/bin/time`, common on Linux and available on many macOS systems. If unavailable, remove the timing wrapper or use the platform's equivalent. The cryptographic operations remain the same.
