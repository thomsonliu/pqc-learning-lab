# Wireshark lab: compare X25519 and X25519MLKEM768

## Preparation

1. Generate the local certificate with `bash labs/05-hybrid-tls/make-certs.sh`.
2. Start a capture on the loopback interface (`lo`, `lo0`, or the Windows loopback/Npcap adapter).
3. Start the TLS server in one terminal and run the client in another.
4. Stop the capture and save it under `outputs/` (the directory is Git-ignored).
5. Repeat with `GROUP=X25519` and `GROUP=X25519MLKEM768`.

Example:

```bash
GROUP=X25519 bash labs/05-hybrid-tls/run-server.sh
GROUP=X25519 bash labs/05-hybrid-tls/run-client.sh
```

Then repeat with the hybrid group. Only one server should be running on port 8443 at a time.

## Display filters

Useful starting filters (field availability and decoding depend on Wireshark version):

```text
tls.handshake.type == 1
tls.handshake.type == 2
tls.handshake.extension.type == 10
tls.handshake.extension.type == 51
```

- ClientHello: inspect supported groups and key_share.
- ServerHello: inspect the selected key share and group where the dissector recognizes it.
- Certificate: inspect the certificate chain and certificate signature algorithm.
- Record the frame lengths for ClientHello and ServerHello. TLS records may be split or coalesced, so document exactly what you measure.

If Wireshark does not decode the hybrid group, update Wireshark before concluding the group was absent. The OpenSSL command output and negotiated group are additional evidence.

## Measurement method

Run at least 10 trials per group in the same environment. Record:
- OpenSSL and Wireshark versions.
- ClientHello and ServerHello frame lengths (bytes).
- Total elapsed client command time (seconds).
- Whether the handshake succeeded.
- Negotiated key exchange group (from OpenSSL output and/or packet decode).
- Certificate public-key type and certificate signature algorithm.

Use median and range rather than a single run. Localhost timing is a microbenchmark, not a realistic network latency estimate.

## Interpretation

The lab certificate is RSA-signed and is used for server authentication. The hybrid group changes key establishment; it does not automatically change certificate authentication to ML-DSA or SLH-DSA. This distinction is central to a complete PQC migration.
