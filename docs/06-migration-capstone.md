# Capstone: enterprise PQC migration plan

## Scenario

You are advising a hypothetical enterprise with:
- Public websites and APIs using TLS.
- Site-to-site and remote-access VPNs.
- Internal certificate authorities and employee/device certificates.
- Code signing for desktop software, containers, firmware, and CI/CD artifacts.
- Encrypted backups and archival storage with multi-year retention.

Assume a mixed estate of cloud services, appliances, employee endpoints, legacy systems, and third-party suppliers. Do not assume every product supports PQC today.

## Deliverable 1 — cryptographic asset inventory

Create an inventory with at least these fields:

| Field | What to record |
|---|---|
| Asset / service | System, application, device, dataset, or protocol |
| Owner | Business and technical owner |
| Use | Key establishment, encryption, signing, authentication, integrity |
| Algorithm | RSA, ECDH/X25519, ECDSA, EdDSA, AES, SHA-2, etc. |
| Parameters | Key size, curve, mode, hash, certificate profile |
| Location | Library, HSM, appliance, cloud service, code/configuration |
| Data lifetime | How long confidentiality or authenticity matters |
| Exposure | Internet, partner, internal, offline |
| Dependency | CA, vendor, library, protocol, hardware |
| Upgrade path | Supported PQC/hybrid options and vendor roadmap |

Include automated discovery where possible, but validate findings manually. Search source code, binaries, certificates, TLS endpoints, VPN configurations, HSM inventories, build pipelines, and vendor documentation.

## Deliverable 2 — prioritize harvest-now-decrypt-later risk

Use a simple qualitative score:

- **Confidentiality lifetime:** How many years must the data remain secret?
- **Exposure / collection likelihood:** Can an adversary plausibly collect the ciphertext now?
- **Cryptographic vulnerability:** Does the data rely on RSA, finite-field DH, or ECC for key establishment?
- **Migration lead time:** How long will procurement, testing, certification, and rollout take?

Prioritize long-lived sensitive data protected by quantum-vulnerable key establishment, even if the data is currently encrypted strongly with AES. A future break of the public-key key-establishment layer may expose recorded traffic or stored ciphertext.

Do not treat all cryptographic uses as identical:
- RSA/ECC key establishment and signatures have different migration requirements.
- Symmetric encryption is not broken by Shor in the same way; key sizes and hash security need separate analysis.
- A PQC KEM does not by itself authenticate a peer.
- A hybrid TLS key exchange does not make a classical certificate signature post-quantum.

## Deliverable 3 — dependency map and CBOM

Build a dependency graph from business service to protocol, library, provider, hardware, certificate profile, and vendor. Produce or evaluate a Cryptographic Bill of Materials (CBOM) that records algorithms, versions, parameters, and where they are used.

Questions:
- Which applications hard-code algorithm names or key sizes?
- Which systems rely on a shared cryptographic library?
- Which HSMs, smart cards, TPMs, or secure elements need firmware updates?
- Which third-party partners terminate TLS or inspect traffic?
- Can certificates and protocol messages carry larger keys/signatures?

## Deliverable 4 — target-state choices

Propose choices by use case, with standards and vendor support verified at design time:

| Use case | Candidate direction | Important caveat |
|---|---|---|
| TLS/VPN key establishment | Standardized ML-KEM, often introduced via hybrid groups such as X25519MLKEM768 | Verify both endpoints, middleboxes, and VPN protocol support |
| General-purpose digital signatures | ML-DSA | Check certificate, HSM, firmware, and ecosystem support |
| Long-term / conservative signature option | SLH-DSA where its properties fit | Larger signatures and performance/operational trade-offs |
| Symmetric data encryption | Continue approved AES-based AEAD; assess key sizes and lifecycle | PQC migration does not require replacing every symmetric primitive |
| Key derivation | Approved KDFs such as HKDF in suitable protocols | Follow protocol specifications; do not design custom composition |

Do not deploy algorithms solely because a library exposes them. Confirm applicable standards, validation requirements, interoperability, and vendor support.

## Deliverable 5 — phased roadmap

A reasonable plan might be:

1. **Discover:** inventory algorithms and data flows; identify long-lived sensitive data and external dependencies.
2. **Prepare:** establish crypto-agility requirements, test environments, vendor commitments, and CBOM processes.
3. **Pilot:** test hybrid TLS and ML-KEM in representative services; test ML-DSA signing in a controlled software pipeline.
4. **Migrate high-priority paths:** prioritize exposed, long-lived confidential data and systems with long replacement cycles.
5. **Expand authentication migration:** update PKI, certificate issuance, code signing, firmware signing, and trust stores.
6. **Retire legacy dependencies:** remove obsolete algorithms only after compatibility, recovery, and rollback criteria are met.
7. **Monitor:** track standards, implementation guidance, vulnerabilities, and supplier readiness.

For each phase define owner, funding, target systems, success criteria, dependencies, rollback plan, and evidence.

## Deliverable 6 — interoperability test matrix

At minimum test:

| Test | Expected evidence |
|---|---|
| PQC-capable client to PQC-capable server | Negotiated intended group/algorithm |
| PQC-capable client to legacy server | Documented fallback or clear failure according to policy |
| Legacy client to migrated server | Compatibility behavior and policy |
| TLS inspection / load balancer path | No silent downgrade or unexpected termination behavior |
| Certificate chain validation | Correct trust, path building, and algorithm policy |
| ML-KEM modified ciphertext | No exposure of a useful validity oracle |
| ML-DSA / SLH-DSA signature validation | Valid message accepted; altered message rejected |
| Large certificate/signature transport | MTU, fragmentation, proxy, and performance behavior |
| Key rotation and recovery | Documented operational recovery and reissuance |
| Cross-vendor implementation | Successful test against independently implemented stack |

Record versions, configuration, test vectors, packet captures, logs, and pass/fail criteria.

## Deliverable 7 — governance

Define:
- A cryptography steering group and accountable service owners.
- Approved algorithm and parameter policy.
- Exception process and expiration dates.
- CBOM update requirements for new systems and releases.
- Vendor evidence requirements.
- Incident and key-compromise procedures.
- Metrics: inventory coverage, percentage of prioritized traffic migrated, interoperability pass rate, and unresolved exceptions.

## Submission checklist

- [ ] Inventory includes all five enterprise domains.
- [ ] HNDL risk is prioritized by data lifetime and exposure.
- [ ] Dependency map and CBOM approach are documented.
- [ ] Target algorithms are mapped to use cases.
- [ ] Phased plan has owners and measurable exit criteria.
- [ ] Interoperability matrix includes legacy and hybrid paths.
- [ ] Certificate authentication is assessed separately from key establishment.
- [ ] Rollback, monitoring, and governance are defined.
