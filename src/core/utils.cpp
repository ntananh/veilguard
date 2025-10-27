#include "veilguard/utils.hpp"
#include <array>
#include <cstdio>
#include <memory>

std::string active_app() {
#ifdef __APPLE__
    FILE* pipe = popen("osascript -e 'tell application \"System Events\" to get name of first process whose frontmost is true'", "r");
    if (!pipe) return "Unknown";
    std::array<char, 128> buffer{};
    std::string result;
    while (fgets(buffer.data(), buffer.size(), pipe) != nullptr) {
        result += buffer.data();
    }
    pclose(pipe);
    if (!result.empty() && result.back() == '\n') result.pop_back();
    return result;
#else
    return "Unsupported";
#endif
}

bool is_screen_sharing() {
#ifdef __APPLE__
    const char* commands[] = {
        "pgrep -x screensharingd >/dev/null && echo true || echo false",
        "pgrep -x zoom.us >/dev/null && echo true || echo false",
        "pgrep -x Discord >/dev/null && echo true || echo false",
        "pgrep -x obs >/dev/null && echo true || echo false",
        "pgrep -i chrome >/dev/null && echo true || echo false"  // Changed this line
    };
    
    for (const char* cmd : commands) {
        FILE* pipe = popen(cmd, "r");
        if (!pipe) continue;
        char buffer[8];
        std::string result;
        if (fgets(buffer, sizeof(buffer), pipe)) result = buffer;
        pclose(pipe);
        if (result.find("true") != std::string::npos)
            return true;
    }
    return false;
#else
    return false;
#endif
}
