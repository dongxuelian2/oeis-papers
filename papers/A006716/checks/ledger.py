"""Independent checks of joined ledgers and of the two exact fixed-point filters."""
from pathlib import Path
import re
from collections import Counter
import sys

here = Path(__file__).resolve().parent
roots = [1, 2, 3, 7, 12, 21, 38, 107, 212, 31488, 70107, 387288, 95610729,
         446653271, 3148717107, 21081079479, 648070211589107021]
assert all(set(str(x*x)) <= set("149") for x in roots)
assert all((m * 5243 >> 19) == m // 100 for m in range(10000))
# At most 10000 roundoff units before extracting the upper word.
assert 10000 * 10000 * 2 + 2 * (10000 << 16) < 2**32
assert all(256*(m // 100) + (m % 100) == m + 156*(m // 100) for m in range(10000))

def ledger(f):
    rows = f.read_text(encoding="utf-8-sig").strip().splitlines()
    assert len(rows) == 7
    ans = {}
    for row in rows[1:]:
        unit, a, b, c, s = re.fullmatch(
             r"units=(\d) cuts=(\d+) matches=(\d+) checked=(\d+) roots=(.*)", row
        ).groups()
        ans[int(unit)] = int(a), int(b), int(c), list(map(int, s.split()))
    assert sorted(ans) == [1, 2, 3, 7, 8, 9]
    for u, (_, _, _, rr) in ans.items():
        assert rr == [x for x in roots if x % 10 == u]
    return rows[0], ans

def check(f, weight):
    line, data = ledger(f)
    low = weight - (8 if weight == 24 else 9)
    if weight == 24:
        assert ledger(here / "reference24.txt") == (line, data)
    else:
        assert line == "prefixes=983920 pairs=215314570"
    log = f.with_suffix(".progress").read_text(encoding="utf-8-sig").strip().splitlines()
    assert log[-1].startswith("complete seconds")
    status = {}
    hist = Counter()
    for row in log:
        if "histogram" not in row:
            continue
        m = re.search(r"unit=(\d) pass6=(\d+) histogram (.*)", row)
        u, q, cells = m.groups()
        part = dict(tuple(map(int, cell.split("="))) for cell in cells.split())
        assert min(part) == low and max(part) <= 65
        cuts, matches, checked, _ = data[int(u)]
        assert cuts == sum(part.values())
        assert checked <= int(q) <= matches
        hist.update(part)
        status[int(u)] = int(q)
    assert sorted(status) == sorted(data)
    print(weight, line)
    total = [0] * 4
    for u, (c, m, k, rr) in sorted(data.items()):
        a = c, m, status[u], k
        print(u, "&", " & ".join(map(str, a)), r"\\")
        total = [i + v for i, v in zip(total, a)]
    print("total", *total, "max_length", max(hist))
    print("Check of known roots, row counters and histogram passed.")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        for arg in sys.argv[1:]:
            f = Path(arg)
            check(f, int(re.search(r"\d+", f.stem)[0]))
    else:
        for f in sorted((here.parent / "records").glob("sparse*.txt")):
            check(f, int(re.search(r"\d+", f.stem)[0]))
