#!/usr/bin/env python3
"""Insecure toy Diffie-Hellman and discrete-log brute force demonstration."""
from time import perf_counter

def modexp(base: int, exponent: int, modulus: int) -> int:
    return pow(base, exponent, modulus)

def recover_exponent(g: int, public: int, p: int, limit: int):
    """Brute-force x in [1, limit] such that g**x == public (mod p)."""
    for x in range(1, limit + 1):
        if modexp(g, x, p) == public:
            return x
    return None

def run_case(p: int, g: int, a: int, b: int):
    A = modexp(g, a, p)
    B = modexp(g, b, p)
    alice_secret = modexp(B, a, p)
    bob_secret = modexp(A, b, p)
    assert alice_secret == bob_secret

    start = perf_counter()
    recovered = recover_exponent(g, A, p, p - 2)
    elapsed = perf_counter() - start

    print(f"\nParameters: p={p}, g={g}")
    print(f"Alice public A = {A}")
    print(f"Bob public B   = {B}")
    print(f"Shared secrets match: {alice_secret == bob_secret}")
    print(f"Alice private exponent: {a}")
    print(f"Brute-force recovered exponent: {recovered}")
    print(f"Brute-force elapsed: {elapsed:.6f} seconds")

def main():
    print("TOY DEMONSTRATION ONLY — never use these parameters for security.")
    # Small teaching group; deliberately trivial to attack.
    run_case(p=23, g=5, a=6, b=15)
    # A somewhat larger toy group. Still not cryptographically secure.
    run_case(p=10007, g=5, a=1234, b=4321)

if __name__ == "__main__":
    main()
