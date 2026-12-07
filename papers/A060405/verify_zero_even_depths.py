#!/usr/bin/env python3
"""Replay all 500 even-depth exclusions (1002 <= j <= 2000) on the zero anchor."""

from pathlib import Path

from verify_extension import forced_divisor

START_DEPTH = 1002
END_DEPTH = 2000


def multiply(a, b, modulus):
    return tuple(
        (a[2 * row] * b[col] + a[2 * row + 1] * b[col + 2]) % modulus
        for row in range(2)
        for col in range(2)
    )


def power(matrix, exponent, modulus):
    result = (1, 0, 0, 1)
    while exponent:
        if exponent & 1:
            result = multiply(result, matrix, modulus)
        matrix = multiply(matrix, matrix, modulus)
        exponent >>= 1
    return result


def value(index, modulus):
    lucas = power((0, 1, 1, 1), index, modulus)
    pell = power((0, 1, 1, 2), index, modulus)
    return (2 * lucas[0] + lucas[1] + pell[1]) % modulus


def verify():
    divisor = forced_divisor()
    table = Path(__file__).with_name("dyadic-even-depths-2000.tsv")
    lines = table.read_text().splitlines()
    assert lines[0].split() == ["depth", "ell"]
    rows = [tuple(map(int, line.split())) for line in lines[1:]]
    depths = list(range(START_DEPTH, END_DEPTH + 1, 2))
    assert len(rows) == 500 and depths == [depth for depth, _ in rows]

    for depth, ell in rows:
        step = 1 << (depth + 2)
        assert ell % 2 == 1 and 0 < ell < step and divisor % ell == 0
        p = 1 + step * ell
        assert p % 5 in (1, 4)
        m = ell * ((3 * ell) % 4)
        index = (m << depth) - 1
        assert 0 < index < p - 1
        assert pow(value(index, p), (p - 1) // 2, p) == p - 1, (depth, ell)

    # Combined with D_* from verify_zero_branch_descent.py (v_2(D_*) = 1002,
    # bit_length(D_*) = 1_439_126), depth 2002 adds a factor of 2^1000, forcing
    # 2^1000 * D_* >= 2^1_440_125 and n >= 2^1000 * D_* - 1 > 10^433520.
    assert (1 << 1_440_125) - 1 > 10**433_520
    print(
        f"Verified {len(rows)} exact witnesses, at every even depth "
        f"{START_DEPTH} through {END_DEPTH} (n > 10^433520)."
    )


if __name__ == "__main__":
    verify()
