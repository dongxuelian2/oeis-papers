"""Check the decimal period assertion using the Cunningham tables and PARI/GP."""

import re
import sys
import subprocess
from pathlib import Path

LIMIT = 376


def candidates(table, sign):
    """Extract divisors printed explicitly. Reconstruct P-cofactors by division."""
    section = table.split("Table 10" + sign + " ", 1)[1].split("Table ", 1)[0]
    section = re.sub(r"\\\s+", "", section)
    rows = re.split(r"(?m)^ {2,4}(\d{1,3}) +", section)
    found = {}
    for key, row in zip(rows[1::2], rows[2::2]):
        m = int(key) * (2 if sign == "+" else 1)
        if not 2 <= m <= LIMIT:
            continue
        row = re.sub(r"\([^)]*\)|[PC]\d+", "", row)
        found[m] = [int(x) for x in re.findall(r"\d+", row)]
    return found


def verify(path, gp):
    table = Path(path).read_text(encoding="ascii", errors="replace")
    hints = candidates(table, "-") | candidates(table, "+")
    # Two lines with both L and M cofactors. Supply one of each pair
    # from Appendix A, entries 10,110M and 10,170L.
    hints[220].append(1395900370916327245555441901)
    hints[340].append(1988731184935761442996825520561)
    values, tests = {1: 9}, 0
    lines = [
        "total=0;",
        "check(m,v)={"
        "if(#Set(v)!=#v || prod(i=1,#v,v[i])!=polcyclo(m,10), error(m));"
        "for(i=1,#v, if(!isprime(v[i]),error(m));total++);}",
    ]
    for m in range(2, LIMIT + 1):
        n = 10**m - 1
        for d in range(1, m):
            if m % d == 0:
                n, rem = divmod(n, values[d])
                if rem:
                    raise ArithmeticError(m)
        values[m] = n
        primes = set()
        for p in hints[m] + [None]:
            if p is None:
                p = n
            if p == 1:
                continue
            if p in primes or n % p:
                raise ArithmeticError((m, p))
            primes.add(p)
            n //= p
        if n != 1:
            raise ArithmeticError(m)
        lines.append(f"check({m},{sorted(primes)})")
        tests += len(primes)
    lines.append("print(total)")
    process = subprocess.run(
        [gp, "-fq", "-s", "256M"], input="\n".join(lines) + "\n",
        text=True, capture_output=True, check=True,
    )
    if process.stderr or process.stdout.strip() != str(tests) or tests != 1371:
        raise ArithmeticError((process.stderr, process.stdout))
    print(f"Verified {LIMIT-1} squarefree values using {tests} prime factors.")


if __name__ == "__main__":
    verify(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "gp")
