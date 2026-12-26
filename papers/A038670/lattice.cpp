// Exact search in the boxes supplied by triples.py.
// Build with g++ -O3 -std=c++20 -fopenmp lattice.cpp -o lattice.
#ifdef NDEBUG
#error "Enable assertions for certificate checks."
#endif
#include <algorithm>
#include <array>
#include <bit>
#include <boost/multiprecision/cpp_int.hpp>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <limits>
#include <numeric>
#include <omp.h>
#include <sstream>
#include <string>
#include <vector>

using boost::multiprecision::uint256_t;
using Big = uint256_t;
using u64 = std::uint64_t;
using i64 = std::int64_t;
using U = __uint128_t;
using I = __int128_t;
constexpr int cap = 48;
Big ten[cap + 1];
U bottom[cap + 1], top[cap + 1];

Big sq(U x) {
    return Big(x) * x;
}

// The floating point estimate only starts the calculation. Every return
// value is certified by consecutive integer squares.
U root(const Big &x) {
    if (!x)
        return 0;
    U r = std::sqrt(x.convert_to<long double>());
    assert(r);
    Big s = sq(r);
    if (s > x) {
        Big d = s - x;
        assert((d >> 128) == 0);
        r -= U(d) / (2 * r);
    } else {
        Big d = x - s;
        assert((d >> 128) == 0);
        r += U(d) / (2 * r);
    }
    while (sq(r) > x)
        --r;
    while (sq(r + 1) <= x)
        ++r;
    return r;
}

I integer(const std::string &word) {
    I r = 0;
    for (char c : word)
        if (c != '-') {
            assert('0' <= c && c <= '9');
            r = 10 * r + c - '0';
        }
    return word[0] == '-' ? -r : r;
}

struct Row {
    i64 lo, hi;
    std::array<I, 3> step;
};
struct Task {
    char tag;
    int i, j, k;
    u64 mask;
    std::array<Row, 3> rows;
    u64 size() const {
        u64 num = 1;
        for (auto &r : rows)
            num *= r.hi - r.lo + 1;
        return num;
    }
};
struct Stats {
    u64 points = 0, in_range = 0, tested = 0, matches = 0;
    void add(const Stats &b) {
        points += b.points;
        in_range += b.in_range;
        tested += b.tested;
        matches += b.matches;
    }
};
void report(const Big &n, int a, int b, int c, Stats &st) {
    assert(n % 10 && n < ten[cap]);
    for (int i : {a, b, c}) {
        Big left = n / ten[i], right = n % ten[i];
        assert(left && right >= ten[i - 1] && sq(root(left)) == left && sq(root(right)) == right);
    }
#pragma omp critical
    std::cout << "TRIPLE " << a << ' ' << b << ' ' << c << ' ' << n << std::endl;
    ++st.matches;
}

template <class F> void each_width(u64 mask, F function) {
    while (mask) {
        int i = std::countr_zero(mask);
        function(i);
        mask &= mask - 1;
    }
}

struct Prefix {
    int g, h, t;
    u64 mask;
    Stats &st;
    U gmin, gmax, hmin, hmax;
    U step2[cap + 1]{}, step5[cap + 1]{};
    Prefix(const Task &job, Stats &st) : g(job.i), h(job.j), t(job.k), mask(job.mask), st(st) {
        gmin = U(ten[g - 1]);
        gmax = U(ten[g]);
        hmin = U(ten[h - 1]);
        hmax = U(ten[h]);
        each_width(mask, [&](int a) {
            int b = a + g, c = b + h;
            assert(c + t <= cap);
            U den = 2 * (top[b] + top[c]);
            U factor = (U)((ten[a] + den - 1) / den);
            U x = 1, y = 1;
            while (x < factor)
                x *= 2;
            while (y < factor)
                y *= 5;
            step2[a] = x;
            step5[a] = y;
        });
    }

    void test(U A, U B, U C) {
        assert(A <= top[t] && B <= top[t + h] && C <= top[t + h + g]);
        // A valid block of at most 38 digits equals its residue modulo 2^128.
        // The unsigned products may wrap. Recheck survivors at full precision.
        if (h <= 38) {
            U m = B * B - A * A * hmax;
            if (m < hmin || m >= hmax)
                return;
        }
        if (g <= 38) {
            U l = C * C - B * B * gmax;
            if (l < gmin || l >= gmax)
                return;
        }
        const Big small = sq(B), head = sq(A) * ten[h];
        if (small < head + ten[h - 1] || small >= head + ten[h])
            return;
        const Big large = sq(C), mid = small * ten[g];
        if (large < mid + ten[g - 1] || large >= mid + ten[g])
            return;
        ++st.in_range;
        const Big L = large - mid;
        const Big offset = large - head * ten[g];
        each_width(mask, [&](int a) {
            int b = a + g, c = b + h;
            Big base = offset * ten[a], edge = base + ten[a];
            U start = root(base + ten[a - 1] - 1) + 1;
            // A primitive triple forces the largest suffix root to be
            // a multiple of at least one of these two prime powers.
            auto check = [&](U step) {
                U u = (start + step - 1) / step * step;
                for (Big s = sq(u); s < edge; u += step, s = sq(u)) {
                    if (u % 10 == 0)
                        continue;
                    ++st.tested;
                    Big first = s - base;
                    if (sq(root(first)) != first)
                        continue;
                    Big second = first + L * ten[a];
                    if (sq(root(second)) == second)
                        report(large * ten[a] + first, a, b, c, st);
                }
            };
            check(step2[a]);
            if (step2[a] > 1)
                check(step5[a]);
        });
    }
};

// Necessary tests on the last six digits of the two intervening blocks.
std::vector<unsigned char> qr[7];
void tables() {
    for (int i = 0, d = 1; i <= 6; ++i, d *= 10) {
        qr[i].resize(d, 0);
        for (int j = 0; j < d; ++j)
            qr[i][u64(j) * j % d] = 1;
    }
}

struct Classes {
    u64 m = 1;
    unsigned count = 0;
    u64 r[4]{};

    // All x with x^2 = v modulo p^e are in the returned classes
    // modulo m. A common p-power is removed before lifting units.
    Classes(U v, int p, int e) {
        u64 pe = 1;
        for (int i = 0; i < e; ++i)
            pe *= p;
        u64 y = v % pe;
        if (!y) {
            for (int k = 0; k < (e + 1) / 2; ++k)
                m *= p;
            count = 1;
            return;
        }
        u64 common = 1;
        while (y % (p * p) == 0) {
            y /= p * p;
            common *= p;
            e -= 2;
        }
        if (y % p == 0)
            return;
        m = pe / common;
        u64 mod = m / common;
        if (p == 2) {
            if (y % std::min(u64(8), mod) != 1)
                return;
            u64 x = 1;
            for (int k = 3; k < e; ++k)
                if ((x * x - y) >> k & 1)
                    x += u64(1) << (k - 1);
            r[count++] = common * x;
            if (e >= 2)
                r[count++] = m - common * x;
            if (e >= 3) {
                r[count++] = r[0] + m / 2;
                r[count++] = r[1] - m / 2;
            }
        } else {
            if (y % 5 != 1 && y % 5 != 4)
                return;
            u64 x = y % 5 == 1 ? 1 : 2;
            for (u64 w = 5; w < mod; w *= 5) {
                U d = U(x) * x;
                u64 carry = (u64(d % (5 * w)) + 5 * w - y % (5 * w)) / w % 5;
                u64 k = 0;
                while ((carry + 2 * (x % 5) * k) % 5)
                    ++k;
                x += k * w;
            }
            r[count++] = common * x;
            r[count++] = m - common * x;
        }
    }
};

template <class F> void modular_roots(U v, int e, U hi, F use) {
    assert(e >= 1 && e <= 24);
    Classes two(v, 2, e);
    if (!two.count)
        return;
    Classes five(v, 5, e);
    if (!five.count)
        return;
    u64 inv = 1;
    for (int i = 0; i < 5; ++i)
        inv *= 2 - five.m * inv;
    assert((five.m * inv - 1) % (two.m) == 0);
    U step = U(two.m) * five.m;
    for (unsigned i = 0; i < two.count; ++i)
        for (unsigned j = 0; j < five.count; ++j) {
            u64 k = ((two.r[i] - five.r[j]) * inv) & (two.m - 1);
            U x = five.r[j] + U(five.m) * k;
            for (; x <= hi; x += step)
                use(x);
        }
}

struct Suffix {
    int a, b, c, g, h, maxlen;
    u64 mask;
    Stats &st;
    int lg, lh;
    Suffix(const Task &job, Stats &st)
        : a(job.i), b(job.j), c(job.k), g(b - a), h(c - b), maxlen(std::bit_width(job.mask) - 1),
          mask(job.mask), st(st), lg(std::min(g, 6)), lh(std::min(h, 6)) {
        assert(c + maxlen <= cap);
        assert(g + h >= maxlen);
    }

    void test(U x, U y, U z) {
        if (x % 10 == 0)
            return;
        ++st.in_range;
        U small;
        if (b <= 38) {
            U d = y * y - x * x;
            small = d / U(ten[a]) % U(ten[lg]);
        } else {
            small = U((sq(y) - sq(x)) / ten[a] % ten[lg]);
        }
        if (!qr[lg][small])
            return;
        Big d = sq(z) - sq(y);
        Big M = d / ten[b];
        if (M < ten[h - 1] || M >= ten[h] || !qr[lh][unsigned(M % ten[lh])])
            return;
        Big L = (sq(y) - sq(x)) / ten[a];
        if (L < ten[g - 1] || L >= ten[g])
            return;
        assert(L * ten[a] + sq(x) == sq(y) && M * ten[b] + sq(y) == sq(z));
        ++st.tested;
        auto accept = [&](U A) {
            Big B2 = sq(A) * ten[h] + M;
            if (sq(root(B2)) != B2)
                return;
            Big C2 = B2 * ten[g] + L;
            if (sq(root(C2)) != C2)
                return;
            report(sq(A) * ten[c] + sq(z), a, b, c, st);
        };
        // For small leading blocks a direct list of A is faster.
        if (maxlen <= 3) {
            each_width(mask, [&](int t) {
                for (U A = bottom[t]; A <= top[t]; ++A)
                    accept(A);
            });
            return;
        }
        // Recover the middle prefix if h is long enough, and
        // otherwise the longest prefix, using a decimal square root.
        int width = h >= maxlen ? h : g + h;
        Big residual = h >= maxlen ? M : M * ten[g] + L;
        int e = (width + maxlen + 1) / 2;
        assert(e <= width);
        U residue = U(residual % ten[e]);
        modular_roots(residue, e, top[width + maxlen], [&](U v) {
            Big v2 = sq(v);
            if (v2 <= residual)
                return;
            Big A2 = (v2 - residual) / ten[width];
            if (!A2 || A2 * ten[width] + residual != v2)
                return;
            U A = root(A2);
            if (sq(A) != A2)
                return;
            each_width(mask, [&](int t) {
                if (bottom[t] <= A && A <= top[t])
                    accept(A);
            });
        });
    }
};

template <class Checker> Stats scan(const Task &job, int a, int b, int c) {
    Stats st;
    st.points = job.size();
    Checker check(job, st);
    const Row &r = job.rows[0], &s = job.rows[1], &t = job.rows[2];
    const U len1 = top[a] - bottom[a], len2 = top[b] - bottom[b], len3 = top[c] - bottom[c];
    for (i64 i = r.lo; i <= r.hi; ++i) {
        std::array<I, 3> initial;
        for (int m = 0; m < 3; ++m)
            initial[m] = i * r.step[m] + t.lo * t.step[m];
        for (i64 j = s.lo; j <= s.hi; ++j) {
            I u = initial[0] + j * s.step[0], v = initial[1] + j * s.step[1],
              w = initial[2] + j * s.step[2];
            for (i64 k = t.lo; k <= t.hi; ++k, u += t.step[0], v += t.step[1], w += t.step[2]) {
                if (U(u) - bottom[a] <= len1 && U(v) - bottom[b] <= len2 &&
                    U(w) - bottom[c] <= len3)
                    check.test(u, v, w);
            }
        }
    }
    return st;
}

void divide(Task job, std::vector<Task> &jobs) {
    if (job.size() < 30000000) {
        jobs.push_back(job);
        return;
    }
    auto &r = *std::max_element(job.rows.begin(), job.rows.end(),
                                [](auto &a, auto &b) { return a.hi - a.lo < b.hi - b.lo; });
    auto last = r.hi;
    r.hi = std::midpoint(r.lo, r.hi);
    divide(job, jobs);
    r.lo = r.hi + 1;
    r.hi = last;
    divide(job, jobs);
}

void self_test() {
    for (unsigned e = 1, m = 10; e <= 6; ++e, m *= 10) {
        std::vector<unsigned char> seen(m, 0);
        for (unsigned v = 0; v < m; ++v) {
            modular_roots(v, e, m - 1, [&](U x) {
                assert(x < m && x * x % m == v && !seen[x]);
                seen[x] = 1;
            });
        }
        assert(std::all_of(seen.begin(), seen.end(), [](auto t) { return t == 1; }));
    }
    // Verify lifted root classes up to the largest modulus used in the search.
    for (int e = 7; e <= 24; ++e)
        for (int p : {2, 5}) {
            u64 mod = 1;
            for (int k = 0; k < e; ++k)
                mod *= p;
            for (u64 r = 1; r < 10000; ++r) {
                u64 unit = (r * 15485863 + 32452843) % mod;
                for (U x = unit; x > 0 && x < mod; x *= p) {
                    U v = x * x % mod;
                    Classes roots(v, p, e);
                    bool found = false;
                    for (unsigned i = 0; i < roots.count; ++i) {
                        U t = roots.r[i];
                        assert(t * t % mod == v);
                        if (x % roots.m == t)
                            found = true;
                    }
                    assert(found);
                }
            }
        }
    for (int m = 1; m <= cap; ++m) {
        U x = top[m];
        assert(root(sq(x) - 1) == x - 1 && root(sq(x)) == x && root(sq(x) + 1) == x);
        assert(sq(x) < ten[m] && sq(x + 1) >= ten[m]);
    }
    std::cout << "All square roots through modulus 10^6 and large prime powers checked.\n";
}

int main(int argc, char **argv) {
    if (argc != 2)
        return 2;
    ten[0] = 1;
    tables();
    for (int i = 1; i <= cap; ++i) {
        ten[i] = ten[i - 1] * 10;
        bottom[i] = root(ten[i - 1] - 1) + 1;
        top[i] = root(ten[i] - 1);
    }
    if (std::string(argv[1]) == "--test") {
        self_test();
        return 0;
    }
    std::ifstream data(argv[1]);
    assert(data);
    std::vector<Task> jobs;
    std::string text;
    u64 lines = 0;
    while (std::getline(data, text)) {
        Task task;
        std::istringstream in(text);
        in >> task.tag >> task.i >> task.j >> task.k >> task.mask;
        assert(in && (task.tag == 'P' || task.tag == 'S') && task.mask);
        for (auto &r : task.rows) {
            in >> r.lo >> r.hi;
            assert(in && r.lo <= r.hi);
            for (auto &v : r.step) {
                std::string number;
                in >> number;
                assert(in);
                v = integer(number);
            }
        }
        divide(task, jobs);
        ++lines;
    }
    assert(data.eof());
    std::sort(jobs.begin(), jobs.end(),
              [](const Task &a, const Task &b) { return a.size() > b.size(); });
    Stats total;
#pragma omp parallel
    {
        Stats local;
#pragma omp for schedule(dynamic)
        for (std::size_t id = 0; id < jobs.size(); ++id) {
            const Task &t = jobs[id];
            if (t.tag == 'P')
                local.add(scan<Prefix>(t, t.k, t.k + t.j, t.k + t.j + t.i));
            else
                local.add(scan<Suffix>(t, t.i, t.j, t.k));
        }
#pragma omp critical
        total.add(local);
    }
    std::cout << "boxes " << lines << ", points " << total.points << ", candidates "
              << total.in_range << ", tests " << total.tested << ", triples " << total.matches
              << '\n';
    return total.matches ? 1 : 0;
}
