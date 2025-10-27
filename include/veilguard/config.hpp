#pragma once
#include <set>
#include <string>

namespace veilguard {
    std::set<std::string> read_config(const std::string& path = "~/.config/veilguard/apps.txt");
}
