"""Reproduce Remark 3.3 and check the quadratic against direct concatenation."""


def combine(left, right, modulus):
    """Return length, q^length, sum q^i and sum i q^i for adjacent ranges."""
    n, a, g, h = left
    t, c, u, v = right
    return (n + t, a * c % modulus, (g + a * u) % modulus,
            (h + a * (v + n * u)) % modulus)


def start(base, width, modulus):
    """Compute the pair just before the first integer of the given width."""
    c = y = 0
    lower = 1
    for _ in range(1, width):
        q = lower * base
        n = q - lower
        data = (0, 1, 0, 0)
        power = (1, q % modulus, 1, 0)
        while n:
            if n & 1:
                data = combine(data, power, modulus)
            n >>= 1
            power = combine(power, power, modulus)
        _, a, g, h = data
        c = (a * c + (q - 1) * g - h) % modulus
        y = ((y + lower * g + h) * pow(a, -1, modulus)) % modulus
        lower = q
    return c, y


def coefficients(base, width, modulus):
    c, y = start(base, width, modulus)
    q = pow(base, width, modulus)
    lower = pow(base, width - 1, modulus)
    delta = q - 1
    x = (1 + lower * delta + c * delta**2) % modulus
    z = (q - lower * delta + y * delta**2) % modulus
    discr = -q * (lower - lower**2 + q*c + y + lower*delta*(y-c) + delta**2*c*y)
    assert (delta**2 * discr - q * (q - x*z)) % modulus == 0
    return x, z, discr % modulus


def direct(base, modulus):
    # Keep the two unnormalized concatenations as ordinary integers.
    ascending = descending = 0
    scale = 1
    width = 0
    q = 1
    for k in range(1, 1001):
        if k == q:
            lower = k
            width += 1
            q *= base
            c, y = start(base, width, modulus)
            assert c == ascending % modulus
            assert (scale*y - descending) % modulus == 0
            x, z, _ = coefficients(base, width, modulus)
        middle = q * ascending + k
        mountain = middle * scale + descending
        t = pow(q, k - lower, modulus)
        poly = q*x*t*t - 2*q*t + z
        assert (poly*scale - t*(q-1)**2*mountain) % modulus == 0
        ascending = middle
        descending += k * scale
        scale *= q


if __name__ == "__main__":
    for b in range(2, 17):
        direct(b, 17**2 * 19**2)
    for p, order, expected in [(11, 2, (1, 1, 55)),
                               (353, 32, (60363, 11327, 21377))]:
        assert pow(10, order, p) == 1 and pow(10, order//2, p) != 1
        values = coefficients(10, 1078, p*p)
        assert values == expected
        print(p*p, values)
