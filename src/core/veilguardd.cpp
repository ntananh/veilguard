#include <iostream>

extern "C" void run_macos_app();

int main() {
    std::cout << "VeilGuard Daemon starting..." << std::endl;
#ifdef __APPLE__
    run_macos_app();
#endif
    return 0;
}
