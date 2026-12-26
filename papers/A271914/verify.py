"""Exhaustive verification on labelled grids, using the Python standard library."""

from itertools import combinations


def forbidden_triples(n):
    """Encode each positive-area isosceles triangle by its three vertex indices."""
    for i, j, k in combinations(range(3*n), 3):
        x, y = divmod(i, 3)
        u, v = divmod(j, 3)
        a, b = divmod(k, 3)
        if (u-x)*(b-y) == (v-y)*(a-x):
            continue
        d = (u-x)**2 + (v-y)**2
        e = (a-x)**2 + (b-y)**2
        f = (a-u)**2 + (b-v)**2
        if d == e or d == f or e == f:
            yield i, j, k


def enumerate_maxima(n):
    """Branch on a vertex. Each selected pair excludes all completing vertices."""
    size = 3*n
    block = [[0]*size for _ in range(size)]
    for triple in forbidden_triples(n):
        for i, j, k in (triple, triple[1:]+triple[:1], triple[2:]+triple[:2]):
            block[i][j] |= 1 << k
            block[j][i] |= 1 << k

    best = 0
    solutions = set()

    def search(chosen, available):
        nonlocal best
        count = chosen.bit_count()
        if count + available.bit_count() < best:
            return
        if not available:
            if count > best:
                best = count
                solutions.clear()
            solutions.add(chosen)
            return

        bit = available & -available
        rest = available ^ bit
        row = block[bit.bit_length()-1]
        allowed = rest
        old = chosen
        while old:
            other = old & -old
            allowed &= ~row[other.bit_length()-1]
            old ^= other
        search(chosen | bit, allowed)
        search(chosen, rest)

    search(0, (1 << size)-1)
    return best, solutions


def layout(columns):
    return sum(1 << (3*x+y) for x, rows in enumerate(columns) for y in rows)


def examples(n):
    if n % 2:
        return {layout([[1, 2]] + [[0]]*(n-1))}
    end = [1, 2]
    grids = {layout([end] + [[0]]*(n-2) + [end]),
             layout([[0, 1]] + [[2]]*(n-2) + [[0, 1]])}
    if n == 6:
        grids.add(layout([[0, 2], [0, 2], [], [], [0, 2], [0, 2]]))
    return grids


if __name__ == "__main__":
    print("columns  maximum  labelled maxima")
    for n in range(1, 17):
        best, solutions = enumerate_maxima(n)
        expected = [0, 3, 4, 4, 5][n] if n <= 4 else n + 2 - n % 2
        if best != expected:
            raise AssertionError((n, best, expected))
        if n >= 5:
            targets = examples(n)
            if not targets <= solutions or (n % 2 == 0 and targets != solutions):
                raise AssertionError((n, "unexpected layouts"))
        print(f"{n:7d}  {best:7d}  {len(solutions):15d}", flush=True)
