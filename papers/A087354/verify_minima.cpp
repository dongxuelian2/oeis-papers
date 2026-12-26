// Exact square-block minima. See minima.tex for the interval proof.
// g++ -O3 -std=c++17 verify_minima.cpp -o verify_minima
// ./verify_minima < b087354.txt     or     ./verify_minima --find n L
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>

using Wide = unsigned __int128;
using Word = std::uint64_t;
Wide ten[39];
bool square[1000];

std::string decimal(Wide x) {
    std::string s;
    do {
        s += char('0' + x % 10);
        x /= 10;
    } while (x);
    std::reverse(s.begin(), s.end());
    return s;
}

// All arguments lie in [1,10^38]. Correct the initial estimate in integers.
Word floor_root(Wide x) {
    Word r = Word(std::sqrt(static_cast<long double>(x)));
    while (Wide(r + 1) * (r + 1) <= x) ++r;
    while (Wide(r) * r > x) --r;
    return r;
}

// Peel a final block. The exact width survives even when its first digit is 0.
bool parses(Word x, int width, int extra) {
    if (width < extra) return false;
    if (!extra) {
        while (width--) {
            if (!square[x % 10]) return false;
            x /= 10;
        }
        return x == 0;
    }
    while (width > extra) {
        if (x % 100 >= 10 && square[x % 100] &&
            parses(x / 100, width - 2, extra - 1)) return true;
        if (extra == 2 && x % 1000 >= 100 && square[x % 1000] &&
            parses(x / 1000, width - 3, 0)) return true;
        if (!square[x % 10]) return false;
        x /= 10;
        --width;
    }
    return false;
}

struct Search {
    int length;
    Wide best; // exclusive upper bound
    Word intervals = 0, roots = 0;

    void visit(Wide p, int digits, int extra) {
        int left = length - digits;
        if (extra && left <= extra) return;
        Wide scale = ten[left], lo = p * scale;
        if (lo >= best) return;
        if (digits && digits >= length / 2) {
            ++intervals;
            Word r = floor_root(lo);
            if (Wide(r) * r < lo) ++r;
            for (Wide z = Wide(r) * r; z < lo + scale && z < best;
                 ++r, z = Wide(r) * r) {
                ++roots;
                if (parses(Word(z - lo), left, extra)) best = z;
            }
            return;
        }
        for (int j : {1, 4, 9}) visit(10 * p + j, digits + 1, extra);
        if (extra >= 1 && left >= 2)
            for (int j : {16, 25, 36, 49, 64, 81})
                visit(100 * p + j, digits + 2, extra - 1);
        if (extra >= 2 && left >= 3)
            for (int j = 10; j <= 31; ++j)
                visit(1000 * p + j * j, digits + 3, extra - 2);
    }
};

Wide run(int n, int length, Wide cap) {
    if (n < 1 || length < n || length > 38 || length > n + 2)
        throw std::runtime_error("require 1 <= n <= L <= min(n+2,38)");
    Wide bound = std::min(ten[length], cap + 1);
    Search s{length, bound};
    s.visit(0, 0, length - n);
    Wide result = s.best == bound ? 0 : s.best;
    std::cout << "n=" << n << " L=" << length << " intervals=" << s.intervals
              << " roots=" << s.roots << " min=" << decimal(result) << std::endl;
    return result;
}

int main(int argc, char** argv) {
    ten[0] = 1;
    for (int i = 1; i <= 38; ++i) ten[i] = ten[i - 1] * 10;
    for (int j = 1; j <= 31; ++j) square[j * j] = true;
    if (argc == 4 && std::string(argv[1]) == "--find") {
        run(std::stoi(argv[2]), std::stoi(argv[3]), ten[38] - 1);
        return 0;
    }
    if (argc != 1) return 2;
    int n, rows = 0;
    std::string s;
    while (std::cin >> n) {
        if (!(std::cin >> s) || s.size() > 38 || s[0] == '0' || n != ++rows)
            return 2;
        Wide target = 0;
        for (char c : s) {
            if (c < '0' || c > '9') return 2;
            target = 10 * target + (c - '0');
        }
        int last = int(s.size());
        if (last < n) return 2;
        for (int length = n; length <= last; ++length) {
            Wide result = run(n, length, target);
            if (result != (length < last ? 0 : target)) return 1;
        }
    }
    return std::cin.eof() && rows == 37 ? 0 : 2;
}
