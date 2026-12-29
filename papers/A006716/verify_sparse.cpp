// A006716 and A027675. Exact decimal prefix and suffix search, see main.tex.
#include <boost/multiprecision/cpp_int.hpp>
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <vector>

using boost::multiprecision::cpp_int;
using Wide = unsigned __int128;
using Count = std::uint64_t;
constexpr int upper_weight = 8, lower_weight = 16;
static_assert(lower_weight >= 9);
constexpr unsigned billion = 1000000000;

bool allowed(int d) { return d == 1 || d == 4 || d == 9; }

std::string ceiling149(std::string s) {
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (allowed(s[i] - '0')) continue;
        s[i] = s[i] < '1' ? '1' : s[i] < '4' ? '4' : '9';
        std::fill(s.begin() + i + 1, s.end(), '1');
        break;
    }
    return s;
}

int change[2][10000]; // fixed width four, or natural width for the leading group
bool ok[100000]; // five digits, including any leading zeros
std::vector<int> ends[100][100];

void prepare() {
    for (int i = 0; i < 10000; ++i) {
        std::string s = std::to_string(i);
        change[1][i] = std::stoi(ceiling149(s)) - i;
        s.insert(0, 4 - s.size(), '0');
        change[0][i] = std::stoi(ceiling149(s)) - i;
    }
    for (int i = 0; i < 100000; ++i)
        ok[i] = allowed(i / 10000) && !change[0][i % 10000];
    for (int x = 0; x < 100; ++x)
        for (int h = 0; h < 100; ++h)
            for (int p = 0; p < 100; ++p) {
                int j = (h + 2 * x * p) % 100;
                if (allowed(j / 10) && allowed(j % 10)) ends[x][h].push_back(p);
            }
}

// Compute ceiling149(p^2) - p^2, from the least significant group upwards.
// The most significant changed group forces every lower digit to 1.
bool feasible(Wide p) {
    Wide y = p * p, delta = 0, scale = 1, tail = 0;
    for (;;) {
        int r = int(y % 10000);
        y /= 10000;
        int diff = change[y == 0][r];
        if (diff) delta = diff * scale + (scale - 1) / 9 - tail;
        if (!y) return delta <= 2 * p;
        tail += r * scale;
        scale *= 10000;
    }
}

bool feasible(const cpp_int& p) {
    if (p < 10000000000000000000ULL) return feasible(p.convert_to<Wide>());
    cpp_int y = p * p;
    return cpp_int(ceiling149(y.str())) <= y + 2 * p;
}

struct Entry {
    unsigned residue, index;
};
std::vector<cpp_int> prefixes;
std::vector<Entry> table[10000][100];
std::map<int, Count> gap[upper_weight + 1];
Count pairs = 0;

// Extend a leading word p by the four highest digits of the lower part.
template<class T>
void overlap(T p, int key, int places, Entry e) {
    if (!places) {
        table[key][e.residue % 100].push_back(e);
        ++pairs;
        return;
    }
    for (int d = (key == 0); d < 10; ++d) {
        T v = 10 * p + d;
        if (feasible(v)) overlap(v, 10 * key + d, places - 1, e);
    }
}

void high(const cpp_int& p, int weight, int zeros, bool stats) {
    for (int d = (p == 0); d < 10; ++d) {
        int w = weight + (d != 0);
        if (w > upper_weight) continue;
        cpp_int v = 10 * p + d;
        if (!feasible(v)) continue;
        if (d) ++gap[w][zeros + 1];
        if (!stats) {
            Entry e{unsigned(v % billion), unsigned(prefixes.size())};
            if (e.index != prefixes.size()) throw std::overflow_error("index");
            prefixes.push_back(v);
            if (v < 1000000000000000ULL)
                overlap(v.convert_to<Wide>(), 0, 4, e);
            else
                overlap(v, 0, 4, e);
        }
        high(v, w, d ? 0 : zeros + 1, stats);
    }
}

template<class T> bool good(T h) {
    while (h > 0) {
        if (!allowed(int(h % 10))) return false;
        h /= 10;
    }
    return true;
}

struct Search {
    unsigned digits[10] = {};
    Count cuts = 0, matches = 0, checked = 0;
    std::vector<cpp_int> roots;

    template<class T>
    void join(const T& x, const T& h, const T& b, int key) {
        ++cuts;
        Count a = Count(x % billion), c = Count(h % billion);
        for (int r : ends[a % 100][c % 100]) {
            const auto& bucket = table[key][r];
            matches += bucket.size();
            for (Entry e : bucket) {
                Count y = (c + 2 * a * e.residue) % billion;
                if (!ok[y % 100000] || change[0][y / 100000]) continue;
                ++checked;
                const cpp_int& p = prefixes[e.index];
                cpp_int q = p * p * b + 2 * p * x + h;
                if (good(q)) roots.push_back(p * b + x);
            }
        }
    }

    // x is the lower k digits, b=10^k, h=floor(x^2/b), key tracks the four highest
    // digits of x, including zeros while the lower word is assembled.
    template<class T>
    void low(T x, T h, T b, int k, int weight, int key) {
        if constexpr (std::is_same_v<T, Wide>) {
            if (k == 37) {
                low<cpp_int>(cpp_int(x), cpp_int(h), cpp_int(b), k, weight, key);
                return;
            }
        }
        unsigned mask = digits[int(h % 10)];
        for (; mask; mask &= mask - 1) {
            int d = __builtin_ctz(mask);
            T y = x + d * b;
            T carry = (h + 2 * d * x + d * d * b) / 10;
            int w = weight + (d != 0), next = d * 1000 + key / 10;
            if (d && good(carry)) roots.emplace_back(y);
            if (w == lower_weight) join<T>(y, carry, b * 10, next);
            else low<T>(y, carry, b * 10, k + 1, w, next);
        }
    }

    bool run(int u) {
        for (int h = 0; h < 10; ++h)
            for (int d = 0; d < 10; ++d)
                if (allowed((h + 2 * u * d) % 10)) digits[h] |= 1u << d;
        if (good(u * u / 10)) roots.emplace_back(u);
        low<Wide>(u, u * u / 10, 10, 1, 1, u * 1000);
        std::sort(roots.begin(), roots.end());
        std::cout << "units=" << u << " cuts=" << cuts << " matches=" << matches
                  << " checked=" << checked << " roots=";
        for (const auto& r : roots) std::cout << " " << r;
        std::cout << std::endl;
        std::vector<cpp_int> expected;
        for (Count x : {1ULL, 2ULL, 3ULL, 7ULL, 12ULL, 21ULL, 38ULL, 107ULL,
                212ULL, 31488ULL, 70107ULL, 387288ULL, 95610729ULL, 446653271ULL,
                3148717107ULL, 21081079479ULL, 648070211589107021ULL}) {
            if (int(x % 10) == u) expected.emplace_back(x);
        }
        return roots == expected;
    }
};

int main(int argc, char** argv) {
    std::string units = argc > 1 ? argv[1] : "123789";
    if (argc > 2 || units.empty() ||
        (units != "0" && units.find_first_not_of("123789") != std::string::npos)) {
        std::cerr << "Usage: verify_sparse [0 | string of units digits]\n";
        return 2;
    }
    prepare();
    high(0, 0, 0, units == "0");
    if (units == "0") {
        for (int w = 1; w <= upper_weight; ++w) {
            std::cout << "weight=" << w;
            for (auto [g, n] : gap[w]) std::cout << " " << g << ":" << n;
            std::cout << "\n";
        }
        return 0;
    }
    std::cout << "prefixes=" << prefixes.size() << " pairs=" << pairs << std::endl;
    bool pass = true;
    for (char c : units)
        if (!Search().run(c - '0')) pass = false;
    return pass ? 0 : 1;
}
