
#ifndef VEILGUARD_UTILS_HPP
#define VEILGUARD_UTILS_HPP

#include <string>
#include <cstdio>
#include <iostream>

// Detect the currently active (frontmost) app on macOS
std::string active_app();

// Detect if screen sharing is active
bool is_screen_sharing();

#endif // VEILGUARD_UTILS_HPP
