#include <gmpxx.h>
#include <iostream>
#include <vector>
#include <set>
#include <limits>
#include <stdexcept>
#include <string>

int main(int argc, char** argv) {
    const unsigned blocks = argc > 1 ? std::stoul(argv[1]) : 120;
    std::vector<unsigned> a{2};
    std::set<unsigned> used{2};
    unsigned mex = 1, remaining = 1;
    mpz_class prefix = 2;
    std::cout << "block,end,length,value,digits\n";
    for (unsigned j = 1; j <= blocks;) {
        unsigned t = mex;
        mpz_class q;
        for (;;) {
            if (!used.count(t)) {
                q = prefix;
                for (unsigned x = t; x; x /= 10) q *= 10;
                q += t;
                if (remaining > 1 || mpz_probab_prime_p(q.get_mpz_t(), 25) > 0) break;
            }
            if (t == std::numeric_limits<unsigned>::max()) throw std::overflow_error("candidate limit");
            ++t;
        }
        a.push_back(t);
        used.insert(t);
        while (used.count(mex)) {
            if (mex == std::numeric_limits<unsigned>::max()) throw std::overflow_error("mex limit");
            ++mex;
        }
        prefix = q;
        if (--remaining == 0) {
            std::cout << j << ',' << a.size() << ',' << a.at(j-1) << ',' << t << ',' << q.get_str().size() << std::endl;
            if (j == blocks) break;
            remaining = a.at(j++);
            prefix = 0;
        }
    }
}
