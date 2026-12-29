// Exact search for an L-digit square made from L-1 square blocks.
// All intervals are half open. The bound 'best' is exclusive.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

using Big = unsigned __int128;
using Word = std::uint64_t;
constexpr Word base = 1000000000;
constexpr Word B = base * base;
constexpr int one[] = {1, 4, 9}, two[] = {16, 25, 36, 49, 64, 81};
Big ten[31];

std::string decimal(Big n) {
    std::string s;
    do {
        s.push_back(char('0' + n % 10));
        n /= 10;
    } while (n);
    std::reverse(s.begin(), s.end());
    return s;
}

// Store x^2 as head * B + tail for 0 <= x <= 10^24.
struct Square {
    Big head;
    Word tail;
    explicit Square(Big x) {
        Big a = x / B, b = x % B, w = b * b;
        head = a * (a * B + 2 * b) + w / B;
        tail = Word(w % B);
    }
    std::string str() const {
        std::string s = decimal(tail);
        return decimal(head) + std::string(18 - s.size(), '0') + s;
    }
};

// Integer Newton iteration starting from an upper bound.
// Obtain floor(y * B / r) by appending two groups of nine zeros.
Big ceiling_root(Big y, Big r) {
    while (true) {
        Big q = y / r, rem = y % r;
        for (int i = 0; i < 2; ++i) {
            rem *= base;
            q = q * base + rem / r;
            rem %= r;
        }
        Big next = (r + q) / 2;
        if (next >= r) return r + (Square(r).head < y);
        r = next;
    }
}

bool is_one(int d) { return d == 1 || d == 4 || d == 9; }
bool is_two(int d) { return std::find(two, two + 6, d) != two + 6; }

// Exactly w digits, all single blocks.
bool plain(Big y, int w) {
    while (w--) {
        if (!is_one(int(y % 10))) return false;
        y /= 10;
    }
    return !y;
}

// Exactly w digits with one two-digit block.
bool single(Big y, int w) {
    while (w >= 2) {
        if (is_two(int(y % 100)) && plain(y / 100, w - 2)) return true;
        if (!is_one(int(y % 10))) return false;
        y /= 10;
        --w;
    }
    return false;
}

constexpr int cut = 100000;
bool maybe[cut];
std::vector<int> extensions[100][100];

void prepare() {
    ten[0] = 1;
    for (int i = 1; i <= 30; ++i) ten[i] = 10 * ten[i - 1];
    // Necessary condition on the last five digits of the part tested
    // by single(). Include a two-digit block straddling the cut.
    for (int i = 0; i < cut; i++) {
        maybe[i] = single(i, 5) || plain(i, 5);
        for (int d : two)
            if (i / 10000 == d % 10 && plain(i % 10000, 4)) maybe[i] = true;
    }
    for (int x = 0; x < 100; ++x)
        for (int h = 0; h < 100; ++h)
            for (int u = 0; u < 100; ++u)
                if (plain((h + 2 * x * u) % 100, 2)) extensions[x][h].push_back(u);
}

struct Search {
    int L, t, s, j;
    Big lower, upper, best;
    Word intervals = 0, high = 0, tails = 0, low = 0;
    static constexpr int group = 5;
    std::vector<int> words;

    void generate(int v, int width) {
        if (width == group) {
            words.push_back(v);
            return;
        }
        for (int d : one) generate(10 * v + d, width + 1);
    }

    // Leading s digits all single. Share one square root among
    // all the five-digit continuations of a parent prefix.
    void prefix(Big p, int k) {
        if (p * ten[L - k - 18] > Square(best).head) return;
        if (k < s - group) {
            for (int a : one) prefix(10 * p + a, k + 1);
            return;
        }
        Big h = p * ten[j + group - 18];
        Big r = ceiling_root(h, upper);
        if (r >= best) return;
        Square z(r);
        Big e = (z.head - h) * B + z.tail;
        auto residual = [r, e](Word v) { return e + v * (2 * r + v); };
        constexpr Word unit = 1ULL << 32;
        Word scale = Word(ten[j] * unit / (2 * r)), offset = Word(e * unit / (2 * r));
        Word last = Word(r % cut);
        for (int a : words) {
            Big y = a * ten[j];
            // Estimate the first offset, then correct in both directions.
            Word v = (a * scale + (unit - 1) - offset) >> 32;
            while (v && residual(v - 1) >= y) --v;
            while (residual(v) < y) ++v;
            if (r + v >= best) break;
            ++intervals;
            for (Big w = residual(v); w < y + ten[j] && r + v < best;
                 w += 2 * (r + v) + 1, ++v) {
                ++high;
                if (maybe[(last + v) * (last + v) % cut] && single(w - y, j)) {
                    best = r + v;
                    break;
                }
            }
        }
    }

    // The last t root digits are x. Test every possible leading part.
    void finish(Big x, Big h) {
        ++tails;
        int k = int(lower / ten[t]);
        Big r = x + k * ten[t];
        if (r < lower) {
            ++k;
            r += ten[t];
        }
        if (r >= best) return;
        int u = int(x % cut) * 2, v = int(h % cut) + u * k;
        for (; r < best; ++k, r += ten[t], v += u) {
            ++low;
            if (maybe[v % cut] && single(h + Big(k) * (2 * x + k * ten[t]), L - t))
                best = r;
        }
    }

    // Lift trailing single blocks in pairs. Here h = floor(x^2 / 10^k).
    void suffix(Big x, Big h, int k) {
        if (k == t) {
            finish(x, h);
            return;
        }
        for (int u : extensions[int(x % 100)][int(h % 100)]) {
            Big x1 = x + ten[k] * u, h1 = (h + u * (x + x1)) / 100;
            suffix(x1, h1, k + 2);
        }
    }

    std::string run(int length, const std::string& target = "") {
        if (length < 28 || length > 48) throw std::runtime_error("28 <= L <= 48");
        L = length;
        t = L / 2;
        s = (L - 1) / 2;
        j = L - s;
        upper = ceiling_root(ten[L - 18], ten[(L + 1) / 2]);
        lower = ceiling_root(ten[L - 19], upper);
        best = upper;
        if (!target.empty()) {
            // For L >= 39 the gap between squares exceeds B.
            if (L < 39 || int(target.size()) != L || target[0] == '0'
                || target.find_first_not_of("0123456789") != std::string::npos)
                throw std::runtime_error("expected a decimal square of length L >= 39");
            Big h = 0;
            for (int i = 0; i < L - 18; ++i) h = 10 * h + target[i] - '0';
            Big r = ceiling_root(h, upper);
            if (Square(r).str() != target) throw std::runtime_error("invalid square");
            best = r + 1;
        }
        Big start = best;
        generate(0, 0);
        prefix(0, 0);
        int k = 2 + t % 2;
        for (int x = 1; Big(x) < ten[k]; ++x)
            if (plain(x * x % ten[k], k)) suffix(x, x * x / ten[k], k);
        std::string result = best < start ? Square(best).str() : "0";
        std::cout << "L=" << L << " intervals=" << intervals << " high=" << high
                  << " tails=" << tails << " low=" << low << " min=" << result
                  << " root=" << decimal(best < start ? best : 0) << std::endl;
        return result;
    }
};

int main(int argc, char** argv) {
    prepare();
    if (argc == 3 && std::string(argv[1]) == "--find") {
        Search{}.run(std::stoi(argv[2]));
        return 0;
    }
    if (argc != 1 && (argc != 3 || std::string(argv[1]) != "--check")) return 2;
    int row = argc == 1 ? 0 : std::stoi(argv[2]);
    if (row && (row < 38 || row > 47)) return 2;
    int n, rows = 0, checked = 0;
    std::string square;
    while (std::cin >> n) {
        if (!(std::cin >> square) || n != ++rows) return 2;
        if (n < 38 || (row && n != row)) continue;
        if (Search{}.run(n + 1, square) != square) return 1;
        ++checked;
    }
    return std::cin.eof() && checked > 0 ? 0 : 2;
}
