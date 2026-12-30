My Post-Quantum Cryptography (PQC) Learning Journey
A six-module personal study log and lab journal for working through the quantum threat to public-key cryptography, lattice math, NIST PQC standards, hybrid TLS 1.3, and enterprise migration.

Safety & scope guardrails: The scripts in Modules 1–2 (toy_dh.py, toy_lwe.py) are intentionally broken/toy examples—I will never use them to protect real data. Modules 3–5 use OpenSSL 3.5+ standardized implementations, and I will only run packet captures and TLS labs on systems and networks I own or am authorized to test.

What I'm Building Toward
Explain why RSA, finite-field Diffie–Hellman, and ECC break under a sufficiently capable fault-tolerant quantum computer, and contrast Shor's vs. Grover's algorithms.

Build intuition with discrete logs and a small Learning With Errors (LWE) system.

Run ML-KEM (FIPS 203) keygen, encapsulation, decapsulation, and implicit rejection checks.

Compare ML-DSA (FIPS 204), SLH-DSA (FIPS 205), and Ed25519 signing/verification sizes and timings.

Benchmark classical X25519 vs. X25519MLKEM768 in TLS 1.3 and inspect the handshakes in Wireshark.

Draft a prioritized PQC migration plan, CBOM approach, and interoperability/rollback matrix.

## Prerequisites

- Basic Python programming, networking, and public-key cryptography.
- Python 3.10+.
- OpenSSL **3.5 or later** built with the required algorithms.
- Wireshark (or tshark).
- A terminal and Git.

## Repository map

```text
pqc-learning-lab/
├── README.md
├── requirements.txt
├── .gitignore
├── labs/
│   ├── 01-classical-threat/
│   │   └── toy_dh.py
│   ├── 02-mathematical-foundations/
│   │   └── toy_lwe.py
│   ├── 03-key-establishment/
│   │   ├── mlkem.sh
│   │   └── inspect_mlkem.sh
│   ├── 04-digital-signatures/
│   │   └── signatures.sh
│   └── 05-hybrid-tls/
│       ├── make-certs.sh
│       ├── run-server.sh
│       └── run-client.sh
├── docs/
│   ├── 06-migration-capstone.md
│   ├── wireshark-lab.md
│   └── troubleshooting.md
└── outputs/                 # generated artifacts; ignored by Git
```

## 0. Setup

On Windows PowerShell, activate the environment with:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
openssl version -a
```

OpenSSL installations vary by operating system and package source. If `ML-KEM-768`, `ML-DSA-65`, or `SLH-DSA-SHA2-128s` is not listed, install or build an OpenSSL 3.5+ distribution that includes the relevant provider/algorithm support. Do not silently substitute a toy implementation.

Create an output directory:

mkdir outputs


## 1. Classical cryptography and the quantum threat

### Concepts

- RSA security is related to integer factorization.
- Finite-field Diffie–Hellman and elliptic-curve cryptography rely on discrete-logarithm problems.
- Shor's algorithm gives a polynomial-time quantum algorithm for factoring and discrete logarithms, assuming a sufficiently large fault-tolerant quantum computer.
- Grover's algorithm offers a generic quadratic speedup for unstructured search. It does not simply “halve every key size” in every practical setting; larger symmetric keys are a common mitigation.
- “Harvest now, decrypt later” describes collecting encrypted traffic or data today for possible decryption in the future.
- Symmetric cryptography and hash functions are affected differently from RSA and ECC. For idealized exhaustive key search, Grover changes the query complexity from roughly \(2^k\) to \(2^{k/2}\), with important practical overheads.

### Lab 1 — toy Diffie–Hellman

Run:

```bash
python labs/01-classical-threat/toy_dh.py
```

The script:
1. Uses a small prime modulus and generator.
2. Creates Alice's and Bob's private exponents.
3. Exchanges public values.
4. Computes the shared secret on both sides.
5. Brute-forces the discrete logarithm to recover Alice's private exponent.
6. Repeats with a somewhat larger toy prime and explains why brute force quickly becomes impractical.

**Experiment:** Change the modulus and private exponents. Record the search-space size and runtime. Do not interpret a few seconds of toy brute force as a meaningful estimate of real-world cryptographic security.

Parameters: p=23, g=5
Alice public A = 8
Bob public B   = 19
Shared secrets match: True
Alice private exponent: 6
Brute-force recovered exponent: 6
Brute-force elapsed: 0.000012 seconds

Parameters: p=10007, g=5
Alice public A = 4873
Bob public B   = 5124
Shared secrets match: True
Alice private exponent: 1234
Brute-force recovered exponent: 1234
Brute-force elapsed: 0.000792 seconds

**Questions**
- Why can an observer compute the public values but not efficiently recover the exponents for appropriately sized real parameters using known classical algorithms?

from the equation and above result, A = g^a mod p, the time used to brute force the A value from both cases is not long even though the p & g value increased a lot, however, to find out the a value will need much more time.


- What information does the shared secret depend on?

S = g^ab mod p = B^a mod p = A^b mod p

from the equation above, Alice got the secret key a, public value B and the public parameters (p,q)

- Why does Shor's algorithm change the long-term security picture?

using the quantum computing, the Shor is not using brute force method, instead, this theory can find out the private exponent much faster.

## 2. Mathematical foundations of PQC

### Concepts

- Modular arithmetic and vector/matrix operations over finite rings.
- Lattices: discrete additive structures in Euclidean space.
- SVP: find a shortest nonzero lattice vector. CVP: find a lattice vector closest to a target.
- LWE: given \(A\), \(b = As + e \pmod q\), recover or distinguish the secret in the presence of small error \(e\).
- Ring-LWE and Module-LWE introduce algebraic structure to obtain efficient constructions. ML-KEM and ML-DSA are module-lattice-based standards.

### Lab 2 — toy LWE

Run:

```bash
python labs/02-mathematical-foundations/toy_lwe.py
```

The script compares:
- A noiseless system, where solving the linear equations modulo a prime can reveal the secret.
- A noisy system, where the small error changes the problem and the simple linear solve no longer recovers the secret.

It also tries a bounded brute-force search for small dimensions. The search is deliberately capped so the exercise remains quick.

**Experiment:** Vary `n`, `m`, `q`, and the error bound in the script. Observe how dimension, sample count, and noise affect recovery. These experiments are intuition-building only, not security estimates.

q=11, m=8, n=3
A =
 [[ 9  1  0]
 [ 7  4  5]
 [ 0  4  7]
 [ 3  9  8]
 [ 7  9  7]
 [ 1  9  7]
 [ 1  3  1]
 [10  8 10]]
Secret s = [3 6 6]

Noiseless system
Recovered secret: [3 6 6]
Exact recovery: True

Noisy system
Small error vector e = [ 1 -1  0  0  1  0  0  0]
b_noisy = [1 8 0 1 8 0 5 6]
A solver that assumes e=0 returns: None
Returned vector equals true secret: False

Interpretation: the clean system is ordinary modular linear algebra.
Noise invalidates that simple equation. This tiny brute-force experiment
is not a security benchmark and may have accidental alternate solutions.

**Questions**
- Why does a small error make the system harder than ordinary linear algebra?

it cant solve the secret by using the linear equation when adding the error to the result.

- Why do real LWE-based schemes need carefully selected parameters and distributions?

Too much error will help to recover the answer. Too less error will easier to guess.

- What efficiency benefits and proof considerations arise from ring/module structure?

In basic LWE, to keep hackers out, we need a huge grid (A) of completely random numbers—say, 768 rows by 768 columns.
• That is 589,824 separate numbers you have to store, send over the internet, and multiply one by one.

Ring only send the 1-line recipe.

By combining multiple ring formulas into a small grid (like a 3×3 matrix of polynomials), Module-LWE hides that pure ring symmetry while keeping the tiny ~1 KB key size and fast NTT speed.

## 3. Post-quantum key establishment: ML-KEM

### Concepts

- A KEM has key generation, encapsulation, and decapsulation operations. It establishes a shared secret; it is not itself an authentication protocol.
- ML-KEM is standardized in NIST FIPS 203 and is derived from Kyber.
- ML-KEM-512, ML-KEM-768, and ML-KEM-1024 are parameter sets associated with NIST security categories 1, 3, and 5 respectively.
- Decapsulation uses implicit rejection: malformed ciphertext handling is designed not to expose a simple validity signal. A modified ciphertext should not be expected to produce the original shared secret; the implementation generally derives a fallback secret rather than returning a helpful “invalid” signal.
- A KEM shared secret is normally fed into a KDF and then used by an authenticated-encryption scheme as part of a larger protocol.

### Lab 3 — ML-KEM encapsulation

Check OpenSSL first:

```bash
openssl version
openssl list -kem-algorithms
```

Run all three parameter sets:

```bash
bash labs/03-key-establishment/mlkem.sh
```

Or run one:

```bash
bash labs/03-key-establishment/mlkem.sh ML-KEM-768
```

The script creates a private key, exports its public key, encapsulates a secret, decapsulates it, and compares the two secret files. It records key/ciphertext sizes and rough operation timings. It also flips a ciphertext byte and checks whether the decapsulated secret still matches the original.

**Expected result:** The unmodified ciphertext produces matching shared secrets. After modification, the decapsulated output should not match the original encapsulated secret. Do not treat a non-match as an error-handling oracle; implicit rejection is specifically intended to avoid exposing a straightforward validity result.

**Questions**
- Why does a KEM not prove who owns the public key?
- What additional protocol mechanism authenticates peers?
- Why must applications use a KDF and authenticated encryption rather than inventing their own key handling?

## 4. Post-quantum digital signatures

### Concepts

- ML-DSA (FIPS 204), derived from CRYSTALS-Dilithium, is a module-lattice-based signature scheme.
- SLH-DSA (FIPS 205), derived from SPHINCS+, is a stateless hash-based signature scheme.
- Ed25519 is a classical elliptic-curve signature and is included as a comparison, not as a post-quantum replacement.
- Signature sizes, public-key sizes, signing speed, verification speed, and operational constraints differ.

### Lab 4 — sign and verify

Run:

```bash
bash labs/04-digital-signatures/signatures.sh
```

The script signs a message with ML-DSA-65, SLH-DSA-SHA2-128s, and Ed25519, verifies each signature, modifies the message, and confirms verification fails. It reports public-key and signature file sizes and approximate timings.

**Questions**
- Which scheme has the largest signature in your environment?
- What operational trade-offs might make hash-based signatures attractive despite larger signatures or slower operations?
- Where are signatures used in your organization: certificates, firmware, package signing, identity, or document signing?

## 5. Hybrid cryptography and TLS 1.3

### Concepts

- Hybrid key establishment combines a classical component (such as X25519) with a PQC component (ML-KEM) in one negotiated key exchange.
- `X25519MLKEM768` is a widely deployed hybrid TLS group name supported by suitable OpenSSL 3.5+ builds.
- TLS 1.3 separates key establishment from authentication. A hybrid key exchange does not automatically make certificate signatures post-quantum.
- Compatibility depends on both endpoints, libraries, providers, middleboxes, and deployment configuration.
- Downgrade resistance is a protocol property; do not infer it merely because a hybrid group appears in a packet capture.

### Lab 5 — local TLS comparison

Generate a local self-signed certificate:

```bash
bash labs/05-hybrid-tls/make-certs.sh
```

Terminal A, classical X25519:

```bash
GROUP=X25519 bash labs/05-hybrid-tls/run-server.sh
```

Terminal B:

```bash
GROUP=X25519 bash labs/05-hybrid-tls/run-client.sh
```

Stop the server, then repeat both terminals with:

```bash
GROUP=X25519MLKEM768
```

The scripts bind the server to `127.0.0.1:8443`, use TLS 1.3, and request the selected group. The client validates the lab certificate using the generated certificate as its trust anchor.

Capture loopback traffic with Wireshark (or capture on the loopback interface). Follow `docs/wireshark-lab.md`.

**Compare**
- ClientHello supported groups and key-share extension.
- ServerHello selected key share/group as decoded by your Wireshark version.
- Packet and handshake sizes.
- Connection setup time over repeated trials.
- Certificate authentication and certificate signature algorithm.

**Questions**
- Is the certificate signature classical or post-quantum in this lab?
- What happens if one endpoint does not support the hybrid group?
- Which middleboxes or TLS inspection devices could affect deployment?

## 6. PQC migration and crypto-agility capstone

Read and complete [`docs/06-migration-capstone.md`](docs/06-migration-capstone.md).

Your deliverables:
1. Cryptographic asset inventory.
2. Data confidentiality lifetime and “harvest now, decrypt later” risk assessment.
3. Dependency map and CBOM approach.
4. Target-state algorithm choices.
5. Prioritized migration roadmap.
6. Interoperability and rollback test matrix.
7. Governance, ownership, and monitoring plan.

## Suggested schedule

| Week | Work | Deliverable |
|---|---|---|
| 1 | Module 1 | DH experiment notes |
| 2 | Module 2 | LWE experiment notes |
| 3 | Module 3 | ML-KEM results table |
| 4 | Module 4 | Signature comparison |
| 5 | Module 5 | Wireshark captures and TLS comparison |
| 6 | Module 6 | Enterprise migration plan |

## Reporting template

For each lab, record:
- Environment: OS, CPU, Python version, OpenSSL version/build.
- Exact commands used.
- Parameters and configuration.
- Observed output and measurements (include units).
- Explanation of the result.
- Limitations and what the result does **not** prove.

## Standards and further reading

- NIST FIPS 203 — Module-Lattice-Based Key-Encapsulation Mechanism Standard (ML-KEM): https://csrc.nist.gov/pubs/fips/203/final
- NIST FIPS 204 — Module-Lattice-Based Digital Signature Standard (ML-DSA): https://csrc.nist.gov/pubs/fips/204/final
- NIST FIPS 205 — Stateless Hash-Based Digital Signature Standard (SLH-DSA): https://csrc.nist.gov/pubs/fips/205/final
- NIST Post-Quantum Cryptography project: https://csrc.nist.gov/projects/post-quantum-cryptography
- OpenSSL documentation: https://docs.openssl.org/

## Contributing

Issues and pull requests are welcome. Keep examples reproducible, document version requirements, and never present toy parameters or toy algorithms as secure.
