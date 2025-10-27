#import <Cocoa/Cocoa.h>
#include "veilguard/utils.hpp"
#include "veilguard/overlay.hpp"
#include "veilguard/config.hpp"
#include <iostream>
#include <thread>
#include <chrono>

@interface VeilGuardApp : NSObject <NSApplicationDelegate>
@end

@implementation VeilGuardApp
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        auto protected_apps = veilguard::read_config("");
        bool overlay_shown = false;
        std::string last_protected_app = "";
        int update_counter = 0;
        
        while (true) {
            std::string app = active_app();
            bool sharing = is_screen_sharing();
            bool is_protected = protected_apps.count(app) > 0;
            
            bool should_show = sharing && is_protected;
            
            if (should_show) {
                if (!overlay_shown || last_protected_app != app) {
                    if (overlay_shown && last_protected_app != app) {
                        veilguard::hide_overlay();
                        std::this_thread::sleep_for(std::chrono::milliseconds(200));
                    }
                    veilguard::show_overlay_for_app(app);
                    overlay_shown = true;
                    last_protected_app = app;
                    update_counter = 0;
                    std::cout << "Overlay SHOWN for " << app << std::endl;
                } else {
                    // Only update after 5 cycles (500ms) to ensure window is created
                    update_counter++;
                    if (update_counter > 5) {
                        veilguard::update_overlay_position(app);
                    }
                }
            } else if (!should_show && overlay_shown) {
                veilguard::hide_overlay();
                overlay_shown = false;
                last_protected_app = "";
                update_counter = 0;
                std::cout << "Overlay HIDDEN" << std::endl;
            }
            
            std::this_thread::sleep_for(std::chrono::milliseconds(100));
        }
    });
}
@end

extern "C" void run_macos_app() {
    @autoreleasepool {
        [NSApplication sharedApplication];
        VeilGuardApp *delegate = [[VeilGuardApp alloc] init];
        [NSApp setDelegate:delegate];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [NSApp run];
    }
}
