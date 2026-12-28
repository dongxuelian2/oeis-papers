// Enumerate every primitive pair of square cuts at distance g <= 12.
// Build with g++ -O3 -std=c++20 narrow.cpp -o narrow.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

using u64 = std::uint64_t;
using u32 = std::uint32_t;
using u128 = __uint128_t;
using i128 = __int128_t;

constexpr int digits = 36;
std::array<u128, digits+1> ten, five;

u64 root(u128 a) {
    u64 r = std::sqrt(static_cast<long double>(a));
    while (u128(r)*r > a) --r;
    while (u128(r+1)*(r+1) <= a) ++r;
    return r;
}

std::string decimal(u128 a) {
    std::string s;
    do {
        s.push_back('0' + a%10);
        a /= 10;
    } while (a);
    std::reverse(s.begin(), s.end());
    return s;
}

struct Prefix {
    u64 block, x;
    u32 next;
};

struct Search {
    int g;
    u64 D, R;
    std::vector<Prefix> pairs;
    std::vector<u32> head;
    u64 visited = 0, hits = 0;

    explicit Search(int gap) : g(gap), D(ten[g]), R(root(D-1)+1) {}

    void add(u64 x, u64 y) {
        const u128 top = u128(y)*y, low = u128(x)*x*D;
        if (top >= low+D/10 && top < low+D)
            pairs.push_back({u64(top-low), x, 0});
    }

    // For P <= x < 2P use the last convergent p/q of sqrt(D) with q <= P.
    void large_prefixes(u64 P, u64 last) {
        u64 m = 0, d = 1, a0 = root(D), a = a0;
        u128 p0 = 0, p = 1, q0 = 1, q = 0;
        while (q0+a*q <= P) {
            u128 p1 = p0+a*p, q1 = q0+a*q;
            p0 = p; p = p1; q0 = q; q = q1;
            m = d*a-m;
            d = (D-m*m)/d;
            a = (a0+m)/d;
        }
        assert(q >= 1 && q <= P);
        // The determinant gives p^{-1} modulo q.
        const i128 det = i128(p*q0)-i128(p0*q);
        assert(det == 1 || det == -1);
        const u64 inv = det == 1 ? q0 : q-q0;
        const u64 upper = std::min(2*P-1, last);
        const int bound = 2+R*q/(2*P);
        for (int j = -2; j <= bound; ++j) {
            i128 offset = (-i128(j)*inv-P) % i128(q);
            if (offset < 0) offset += q;
            for (u64 x = P+offset; x <= upper; x += q) {
                const u128 num = i128(x*p)+j;
                assert(num % q == 0);
                add(x, num/q);
            }
        }
    }

    std::size_t bucket(u64 z) const {
        z ^= z >> 29;
        z *= 0x9e3779b97f4a7c15ULL;
        z ^= z >> 32;
        return z & (head.size()-1);
    }

    void prefixes() {
        const u64 last = root(ten[digits-g-1]-1);
        for (u64 x = 1; x <= std::min(R, last); ++x) {
            const u128 low = u128(x)*x*D;
            const u64 high = root(low+D-1);
            for (u64 y = root(low+D/10-1)+1; y <= high; ++y) add(x, y);
        }
        if (g%2)
            for (u64 P = R+1; P <= last; P *= 2) large_prefixes(P, last);
        assert(pairs.size() < UINT32_MAX);
        std::size_t size = 1;
        while (size < 2*pairs.size()) size *= 2;
        head.assign(size, 0);
        for (u32 i = 0; i < pairs.size(); ++i) {
            auto& slot = head[bucket(pairs[i].block)];
            pairs[i].next = slot;
            slot = i+1;
        }
    }

    void match(int m, u64 u, u64 w) {
        const u128 square = u128(w)*w;
        const u64 block = square/ten[m];
        assert(square-block*ten[m] == u128(u)*u);
        assert(block >= D/10 && block < D && u%10);
        ++visited;
        for (u32 j = head[bucket(block)]; j; j = pairs[j-1].next) {
            const Prefix& p = pairs[j-1];
            const u128 x2 = u128(p.x)*p.x;
            if (p.block == block && x2 < ten[digits-g-m]) {
                std::cout << g << ' ' << m << ' '
                          << decimal(x2*ten[g+m]+square) << '\n';
                ++hits;
            }
        }
    }

    // Divide both roots u,w by G. Then Y = w/G, X = u/G satisfy
    // Y = +/- X modulo P and independently modulo Q.
    void suffixes(int m, int i, int j) {
        const u64 G = (u64(1)<<i)*five[j];
        const u64 lo = root(ten[m-1]-1)/G+1, hi = root(ten[m]-1)/G;
        const u64 bottom = root(ten[m+g-1]-1)/G+1, top = root(ten[m+g]-1)/G;
        if (lo > hi || bottom > top) return;
        const u128 P = 2*i >= m ? 1 : u128(1)<<std::max(1, m-2*i-1);
        const u128 Q = five[std::max(0, m-2*j)];
        if (std::max(P,Q) > top+hi) return;
        const u64 T = std::max(P,Q), S = std::min(P,Q);
        for (int sign : {1, -1}) {
            if (sign < 0 && T <= 2) continue;
            for (int other : {1, -1}) {
                if (other < 0 && S <= 2) continue;
                const bool equal = sign == other;
                const u64 inc = equal ? S : (S%2 ? 1 : 2);
                const u64 first = (bottom-hi+T-1)/T;
                const u64 last = (top+hi)/T;
                for (u64 k = (first+inc-1)/inc*inc; k <= last; k += inc) {
                    // Y = k*T + sign*X. With opposite signs,
                    // 2*X = -sign*k*T (mod S).
                    const u64 t = k*T;
                    u64 start = lo, step = 1;
                    if (!equal) {
                        step = S%2 ? S : S/2;
                        u64 rem = ((t+(t%2)*S)/2)%step;
                        if (sign > 0 && rem) rem = step-rem;
                        start += (rem+step-lo%step)%step;
                    }
                    for (u64 x = start; x <= hi; x += step) {
                        if ((2*i < m && x%2 == 0) || (2*j < m && x%5 == 0))
                            continue;
                        if (sign < 0 && t < x) continue;
                        const u64 y = sign > 0 ? t+x : t-x;
                        if (y >= bottom && y <= top) match(m, G*x, G*y);
                    }
                }
            }
        }
    }

    void run() {
        prefixes();
        for (int m = 1; m+g < digits; ++m) {
            suffixes(m, 0, 0);
            for (int i = 1; i <= (m+1)/2; ++i) {
                suffixes(m, i, 0);
                suffixes(m, 0, i);
            }
        }
        std::cout << "# " << g << ' ' << pairs.size() << ' ' << visited
                  << ' ' << hits << '\n';
    }
};

int main(int argc, char** argv) {
    ten[0] = five[0] = 1;
    for (int i = 1; i <= digits; ++i) {
        ten[i] = ten[i-1]*10;
        five[i] = five[i-1]*5;
    }
    std::ios::sync_with_stdio(false);
    const int first = argc > 1 ? std::stoi(argv[1]) : 1;
    const int last = argc > 1 ? first : 12;
    assert(first >= 1 && last <= 12);
    for (int g = first; g <= last; ++g) Search(g).run();
}
