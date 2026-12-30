#!/usr/bin/env python3
"""Toy LWE: compare a noiseless modular linear system with a noisy one."""
import itertools
import numpy as np

def solve_noiseless(A, b, q):
    """Brute-force a small secret vector; suitable only for tiny teaching parameters."""
    m, n = A.shape
    for candidate in itertools.product(range(q), repeat=n):
        s = np.array(candidate, dtype=np.int64)
        if np.array_equal((A @ s) % q, b % q):
            return s
    return None

def main():
    rng = np.random.default_rng(2026)
    q, m, n = 11, 8, 3
    A = rng.integers(0, q, size=(m, n), dtype=np.int64)
    s = rng.integers(0, q, size=n, dtype=np.int64)

    print("TOY LWE ONLY — not a secure implementation.")
    print(f"q={q}, m={m}, n={n}")
    print("A =\n", A)
    print("Secret s =", s)

    # Noiseless case: b = A s mod q.
    b_clean = (A @ s) % q
    recovered_clean = solve_noiseless(A, b_clean, q)
    print("\nNoiseless system")
    print("Recovered secret:", recovered_clean)
    print("Exact recovery:", recovered_clean is not None and np.array_equal(recovered_clean, s))

    # LWE case: small integer errors, reduced modulo q.
    # The error is sampled from {-1, 0, 1}; values are small relative to q.
    e = rng.integers(-1, 2, size=m, dtype=np.int64)
    b_noisy = (A @ s + e) % q
    recovered_noisy = solve_noiseless(A, b_noisy, q)
    print("\nNoisy system")
    print("Small error vector e =", e)
    print("b_noisy =", b_noisy)
    print("A solver that assumes e=0 returns:", recovered_noisy)
    print("Returned vector equals true secret:",
          recovered_noisy is not None and np.array_equal(recovered_noisy, s))
    print("\nInterpretation: the clean system is ordinary modular linear algebra.")
    print("Noise invalidates that simple equation. This tiny brute-force experiment")
    print("is not a security benchmark and may have accidental alternate solutions.")

if __name__ == "__main__":
    main()
