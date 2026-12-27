#!/usr/bin/env bash
# Builds the two helpers that the pictures need. Only for one run on a Mac of GitHub.
# Usage: tools/mac/helpers.sh
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/../lib.sh"
# shellcheck source=tools/mac/shared.sh
source "${TOOLS_DIR}/mac/shared.sh"

cat >"${OUT}/display.m" <<'SOURCE'
// Gives this Mac a second display of 1440 x 900 points with two pixels to each point, makes it the
// main one and keeps it as long as this program runs. Only for a Mac of GitHub.
#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>

@interface CGVirtualDisplayMode : NSObject
- (instancetype)initWithWidth:(NSUInteger)width
                       height:(NSUInteger)height
                  refreshRate:(double)rate;
@end

@interface CGVirtualDisplaySettings : NSObject
@property(nonatomic) unsigned int hiDPI;
@property(retain, nonatomic) NSArray<CGVirtualDisplayMode *> *modes;
@end

@interface CGVirtualDisplayDescriptor : NSObject
@property(retain, nonatomic) dispatch_queue_t queue;
@property(retain, nonatomic) NSString *name;
@property(nonatomic) unsigned int maxPixelsWide;
@property(nonatomic) unsigned int maxPixelsHigh;
@property(nonatomic) CGSize sizeInMillimeters;
@property(nonatomic) unsigned int productID;
@property(nonatomic) unsigned int vendorID;
@property(nonatomic) unsigned int serialNum;
@end

@interface CGVirtualDisplay : NSObject
@property(readonly, nonatomic) unsigned int displayID;
- (instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)descriptor;
- (BOOL)applySettings:(CGVirtualDisplaySettings *)settings;
@end

static void choose(CGDirectDisplayID display) {
  NSDictionary *all = @{(__bridge NSString *)kCGDisplayShowDuplicateLowResolutionModes : @YES};
  NSArray *modes = CFBridgingRelease(
      CGDisplayCopyAllDisplayModes(display, (__bridge CFDictionaryRef)all));
  CGDisplayModeRef found = NULL;
  for (id one in modes) {
    CGDisplayModeRef mode = (__bridge CGDisplayModeRef)one;
    printf("mode %zu x %zu with %zu x %zu pixels\n", CGDisplayModeGetWidth(mode),
           CGDisplayModeGetHeight(mode), CGDisplayModeGetPixelWidth(mode),
           CGDisplayModeGetPixelHeight(mode));
    if (CGDisplayModeGetWidth(mode) == 1440 && CGDisplayModeGetPixelWidth(mode) == 2880) {
      found = mode;
    }
  }
  CGDirectDisplayID old = CGMainDisplayID();
  CGDisplayConfigRef change;
  CGBeginDisplayConfiguration(&change);
  if (found) CGConfigureDisplayWithDisplayMode(change, display, found, NULL);
  CGConfigureDisplayOrigin(change, display, 0, 0);
  if (old != display) CGConfigureDisplayOrigin(change, old, 1440, 0);
  CGError result = CGCompleteDisplayConfiguration(change, kCGConfigureForSession);
  printf("found the mode: %d, result %d, main display %u, was %u\n", found != NULL, result,
         CGMainDisplayID(), old);
  CGWarpMouseCursorPosition(CGPointMake(1439, 899));
}

int main(void) {
  @autoreleasepool {
    CGVirtualDisplayDescriptor *descriptor = [[CGVirtualDisplayDescriptor alloc] init];
    descriptor.queue = dispatch_get_main_queue();
    descriptor.name = @"Pictures";
    descriptor.maxPixelsWide = 2880;
    descriptor.maxPixelsHigh = 1800;
    descriptor.sizeInMillimeters = CGSizeMake(302, 189);
    descriptor.productID = 0x1234;
    descriptor.vendorID = 0x3456;
    descriptor.serialNum = 1;
    CGVirtualDisplay *display = [[CGVirtualDisplay alloc] initWithDescriptor:descriptor];
    CGVirtualDisplaySettings *settings = [[CGVirtualDisplaySettings alloc] init];
    settings.hiDPI = 1;
    settings.modes = @[
      [[CGVirtualDisplayMode alloc] initWithWidth:2880 height:1800 refreshRate:60],
      [[CGVirtualDisplayMode alloc] initWithWidth:1440 height:900 refreshRate:60],
    ];
    printf("applied %d, display %u\n", [display applySettings:settings], display.displayID);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
      choose(display.displayID);
      fflush(stdout);
    });
    [NSApplication sharedApplication];
    [NSApp run];
    printf("%u\n", display.displayID);
  }
}
SOURCE
cat >"${OUT}/windows.m" <<'SOURCE'
// Prints the windows of the app: number, layer and place of each.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

int main(void) {
  @autoreleasepool {
    NSArray *all = CFBridgingRelease(CGWindowListCopyWindowInfo(
        kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID));
    for (NSDictionary *one in all) {
      if (![one[(id)kCGWindowOwnerName] isEqual:@"Calendar Hours"]) continue;
      NSDictionary *place = one[(id)kCGWindowBounds];
      printf("%d %d %d %d %d %d\n", [one[(id)kCGWindowNumber] intValue],
             [one[(id)kCGWindowLayer] intValue], [place[@"X"] intValue], [place[@"Y"] intValue],
             [place[@"Width"] intValue], [place[@"Height"] intValue]);
    }
  }
}
SOURCE
for tool in display windows; do
  clang -fobjc-arc -framework AppKit -framework CoreGraphics -o "${OUT}/${tool}" "${OUT}/${tool}.m"
done
