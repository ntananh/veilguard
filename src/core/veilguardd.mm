// veilguardd.cpp
#include <iostream>
#include <thread>
#include <chrono>
#include <string>
#include "veilguard/utils.hpp"
#include "veilguard/overlay.hpp"
#include "veilguard/config.hpp"

#ifdef __APPLE__
#import <Cocoa/Cocoa.h>

@interface VeilGuardApp : NSObject <NSApplicationDelegate>
@end

@implementation VeilGuardApp
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        auto protected_apps = veilguard::read_config("");
        bool overlay_shown = false;
        
        while (true) {
            std::string app = active_app();
            bool sharing = is_screen_sharing();
            bool is_protected = protected_apps.count(app) > 0;
            
            bool should_show = sharing && is_protected;
            
            if (should_show && !overlay_shown) {
                int screen = veilguard::get_screen_for_app(app);
                if (screen >= 0) {
                    veilguard::show_overlay_on_screen(screen);
                    overlay_shown = true;
                    std::cout << "Overlay SHOWN on screen " << screen << " for " << app << std::endl;
                }
            } else if (!should_show && overlay_shown) {
                veilguard::hide_overlay();
                overlay_shown = false;
                std::cout << "Overlay HIDDEN" << std::endl;
            }
            
            std::this_thread::sleep_for(std::chrono::seconds(2));
        }
    });
}
@end
#endif

int main(int argc, char *argv[]) {
    std::cout << "VeilGuard Daemon starting..." << std::endl;
    
#ifdef __APPLE__
    @autoreleasepool {
        [NSApplication sharedApplication];
        VeilGuardApp *delegate = [[VeilGuardApp alloc] init];
        [NSApp setDelegate:delegate];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [NSApp run];
    }
#endif
    
    return 0;
}
