
#include "veilguard/config.hpp"
#include <set>
#include <string>
#include <iostream>

namespace veilguard {
std::set<std::string> read_config(const std::string&) {
    std::cout << "[config] stub read_config()\n";
    // return a dummy protected app
    return {"Notes"};
}
}
