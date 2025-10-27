#import <Cocoa/Cocoa.h>
#import <CoreGraphics/CoreGraphics.h>
#import "veilguard/overlay.hpp"

static NSMutableArray<NSWindow *> *gOverlayWindows = nil;

namespace veilguard {

CGRect get_window_bounds_for_app(const std::string& app_name) {
    NSString *appName = [NSString stringWithUTF8String:app_name.c_str()];
    NSArray<NSRunningApplication *> *apps = [[NSWorkspace sharedWorkspace] runningApplications];
    
    NSLog(@"[VeilGuard] Looking for app: %@", appName);
    
    for (NSRunningApplication *app in apps) {
        if ([[app localizedName] isEqualToString:appName]) {
            NSLog(@"[VeilGuard] Found app with PID: %d", [app processIdentifier]);
            
            CFArrayRef windowList = CGWindowListCopyWindowInfo(
                kCGWindowListOptionAll,
                kCGNullWindowID
            );
            
            if (!windowList) {
                NSLog(@"[VeilGuard] No window list");
                continue;
            }
            
            int windowCount = 0;
            for (NSDictionary *window in (__bridge NSArray *)windowList) {
                NSNumber *pid = window[(id)kCGWindowOwnerPID];
                if ([pid intValue] == [app processIdentifier]) {
                    windowCount++;
                    NSDictionary *bounds = window[(id)kCGWindowBounds];
                    if (!bounds) continue;
                    
                    CGRect rect;
                    CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)bounds, &rect);
                    
                    NSLog(@"[VeilGuard] Window %d: (%.0f, %.0f, %.0fx%.0f)", 
                          windowCount, rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
                    
                    if (rect.size.width < 100 || rect.size.height < 100) {
                        NSLog(@"[VeilGuard] Skipping small window");
                        continue;
                    }
                    
                    CFRelease(windowList);
                    NSLog(@"[VeilGuard] Using window bounds: (%.0f, %.0f, %.0fx%.0f)", 
                          rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
                    return rect;
                }
            }
            
            NSLog(@"[VeilGuard] Found %d windows for app", windowCount);
            CFRelease(windowList);
        }
    }
    
    NSLog(@"[VeilGuard] No valid window found, returning CGRectZero");
    return CGRectZero;
}

int get_screen_for_app(const std::string& app_name) {
    __block int result = -1;
    
    dispatch_sync(dispatch_get_main_queue(), ^{
        CGRect rect = get_window_bounds_for_app(app_name);
        if (CGRectIsEmpty(rect)) return;
        
        NSArray<NSScreen *> *screens = [NSScreen screens];
        for (NSUInteger i = 0; i < screens.count; i++) {
            NSRect screenFrame = [screens[i] frame];
            if (CGRectIntersectsRect(rect, screenFrame)) {
                result = (int)i;
                return;
            }
        }
    });
    
    return result;
}

void show_overlay_on_screen(int screen_index) {
    // Not used anymore
}

void show_overlay_for_app(const std::string& app_name) {
    CGRect appRect = get_window_bounds_for_app(app_name);
    if (CGRectIsEmpty(appRect)) {
        NSLog(@"[VeilGuard] No window found for %s", app_name.c_str());
        return;
    }
    
    dispatch_sync(dispatch_get_main_queue(), ^{
        @autoreleasepool {
            if (gOverlayWindows && gOverlayWindows.count > 0) return;
            
            gOverlayWindows = [[NSMutableArray alloc] init];
            
            // Find which screen has the app
            NSArray<NSScreen *> *screens = [NSScreen screens];
            NSScreen *appScreen = nil;
            
            for (NSScreen *screen in screens) {
                NSRect screenFrame = [screen frame];
                if (CGRectIntersectsRect(appRect, screenFrame)) {
                    appScreen = screen;
                    break;
                }
            }
            
            if (!appScreen) appScreen = [NSScreen mainScreen];
            
            // Get ALL screens to find total height for coordinate conversion
            CGFloat maxY = 0;
            for (NSScreen *screen in screens) {
                CGFloat screenMaxY = screen.frame.origin.y + screen.frame.size.height;
                if (screenMaxY > maxY) maxY = screenMaxY;
            }
            
            // Convert from CG coordinates to Cocoa coordinates
            NSRect windowFrame = NSMakeRect(
                appRect.origin.x,
                maxY - appRect.origin.y - appRect.size.height,
                appRect.size.width,
                appRect.size.height
            );
            
            NSLog(@"[VeilGuard] Converting CG rect (%.0f, %.0f, %.0fx%.0f) to Cocoa rect (%.0f, %.0f, %.0fx%.0f) with maxY=%.0f",
                  appRect.origin.x, appRect.origin.y, appRect.size.width, appRect.size.height,
                  windowFrame.origin.x, windowFrame.origin.y, windowFrame.size.width, windowFrame.size.height, maxY);
            
            NSWindow *window = [[NSWindow alloc] initWithContentRect:windowFrame
                                                           styleMask:NSWindowStyleMaskBorderless
                                                             backing:NSBackingStoreBuffered
                                                               defer:NO
                                                              screen:appScreen];
            
            [window setLevel:NSFloatingWindowLevel + 1];
            [window setOpaque:NO];
            [window setBackgroundColor:[NSColor clearColor]];
            [window setIgnoresMouseEvents:YES];
            [window setHidesOnDeactivate:NO];
            [window setCanHide:NO];
            [window setCollectionBehavior:
                NSWindowCollectionBehaviorCanJoinAllSpaces |
                NSWindowCollectionBehaviorStationary];
            
            NSView *blackView = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, windowFrame.size.width, windowFrame.size.height)];
            [blackView setWantsLayer:YES];
            blackView.layer.backgroundColor = [[NSColor colorWithWhite:0 alpha:1.0] CGColor];
            
            [window setContentView:blackView];
            [window orderFrontRegardless];
            [gOverlayWindows addObject:window];
            
            NSLog(@"[VeilGuard] Overlay shown for %s at (%.0f, %.0f, %.0fx%.0f)", 
                  app_name.c_str(), windowFrame.origin.x, windowFrame.origin.y, 
                  windowFrame.size.width, windowFrame.size.height);
        }
    });
}

void show_overlay() {
    dispatch_sync(dispatch_get_main_queue(), ^{
        @autoreleasepool {
            if (gOverlayWindows && gOverlayWindows.count > 0) return;
            gOverlayWindows = [[NSMutableArray alloc] init];
            
            for (NSScreen *screen in [NSScreen screens]) {
                NSRect frame = [screen frame];
                NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                               styleMask:NSWindowStyleMaskBorderless
                                                                 backing:NSBackingStoreBuffered
                                                                   defer:NO];
                
                [window setLevel:NSScreenSaverWindowLevel];
                [window setOpaque:NO];
                [window setBackgroundColor:[NSColor clearColor]];
                [window setIgnoresMouseEvents:YES];
                [window setHidesOnDeactivate:NO];
                [window setCanHide:NO];
                [window setCollectionBehavior:
                    NSWindowCollectionBehaviorCanJoinAllSpaces |
                    NSWindowCollectionBehaviorFullScreenAuxiliary |
                    NSWindowCollectionBehaviorStationary |
                    NSWindowCollectionBehaviorIgnoresCycle];
                
                NSView *blackView = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, frame.size.width, frame.size.height)];
                [blackView setWantsLayer:YES];
                blackView.layer.backgroundColor = [[NSColor colorWithWhite:0 alpha:1.0] CGColor];
                
                [window setContentView:blackView];
                [window makeKeyAndOrderFront:nil];
                [gOverlayWindows addObject:window];
            }
            
            NSLog(@"[VeilGuard] Overlay shown on all screens");
        }
    });
}

void hide_overlay() {
    dispatch_sync(dispatch_get_main_queue(), ^{
        @autoreleasepool {
            if (!gOverlayWindows) return;
            
            for (NSWindow *window in gOverlayWindows) {
                [window orderOut:nil];
            }
            [gOverlayWindows removeAllObjects];
            gOverlayWindows = nil;
            
            NSLog(@"[VeilGuard] Overlay hidden");
        }
    });
}

void update_overlay_position(const std::string& app_name) {
    CGRect appRect = get_window_bounds_for_app(app_name);
    if (CGRectIsEmpty(appRect)) return;
    
    dispatch_sync(dispatch_get_main_queue(), ^{
        @autoreleasepool {
            if (!gOverlayWindows || gOverlayWindows.count == 0) return;
            
            NSWindow *overlayWindow = gOverlayWindows[0];
            
            NSArray<NSScreen *> *screens = [NSScreen screens];
            CGFloat maxY = 0;
            for (NSScreen *screen in screens) {
                CGFloat screenMaxY = screen.frame.origin.y + screen.frame.size.height;
                if (screenMaxY > maxY) maxY = screenMaxY;
            }
            
            NSRect windowFrame = NSMakeRect(
                appRect.origin.x,
                maxY - appRect.origin.y - appRect.size.height,
                appRect.size.width,
                appRect.size.height
            );
            
            [overlayWindow setFrame:windowFrame display:YES];
        }
    });
}

} // namespace veilguard
