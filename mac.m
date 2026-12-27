#import <AppKit/AppKit.h>

uint64_t bleed_reduce_motion(void) {
    return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion ? 1 : 0;
}

// Held letters repeat. The accent popover would insert its pick beside the letter, because `ui`
// ignores the replacement range AppKit sends with it.
void bleed_repeat_held_keys(void) {
    [NSUserDefaults.standardUserDefaults registerDefaults:@{ @"ApplePressAndHoldEnabled": @NO }];
}

enum { LEFT = 1, RIGHT = 2, TOP = 4, BOTTOM = 8 };
static const CGFloat EDGE = 5, CORNER = 16;

static int edges_at(NSWindow *w, NSPoint p) {
    CGFloat right = w.frame.size.width - p.x, top = w.frame.size.height - p.y;
    if (MIN(MIN(p.x, right), MIN(p.y, top)) > EDGE) return 0;
    return (p.x <= CORNER ? LEFT : right <= CORNER ? RIGHT : 0)
        | (p.y <= CORNER ? BOTTOM : top <= CORNER ? TOP : 0);
}

// Dragging a window edge normally runs inside an AppKit loop that does not return until the mouse
// is released, so the text could not be wrapped before that. Here every step of the drag is an
// ordinary event. A second click still goes to AppKit, which grows the window to the screen's edge.
void bleed_resize_live(void) {
    __block int edges = 0;
    __block NSRect from;
    __block CGPoint grab;
    [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskLeftMouseDown | NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp
                                          handler:^NSEvent *(NSEvent *e) {
        NSWindow *w = e.window;
        if (e.type == NSEventTypeLeftMouseDown) {
            edges = 0;
            BOOL sizable = (w.styleMask & NSWindowStyleMaskResizable) && !(w.styleMask & NSWindowStyleMaskFullScreen);
            if (!sizable || e.clickCount > 1) return e;
            edges = edges_at(w, e.locationInWindow);
            from = w.frame;
            grab = CGEventGetLocation(e.CGEvent);
            if (edges) [w makeKeyAndOrderFront:nil];
            return edges ? nil : e;
        }
        if (!edges) return e;
        if (e.type == NSEventTypeLeftMouseUp) {
            edges = 0;
            return nil;
        }
        CGPoint at = CGEventGetLocation(e.CGEvent);
        CGFloat dx = at.x - grab.x, dy = at.y - grab.y;
        CGFloat width = from.size.width + (edges & RIGHT ? dx : edges & LEFT ? -dx : 0);
        CGFloat height = from.size.height + (edges & BOTTOM ? dy : edges & TOP ? -dy : 0);
        NSSize least = [w frameRectForContentRect:(NSRect){ .size = w.contentMinSize }].size;
        width = MAX(width, MAX(least.width, w.minSize.width));
        // AppKit pushes a window that reaches under the menu bar down, bottom edge included.
        if (edges & TOP && w.screen) height = MIN(height, NSMaxY(w.screen.visibleFrame) - from.origin.y);
        height = MAX(height, MAX(least.height, w.minSize.height));
        [w setFrame:NSMakeRect(edges & LEFT ? NSMaxX(from) - width : from.origin.x,
                               edges & BOTTOM ? NSMaxY(from) - height : from.origin.y, width, height)
            display:NO];
        return nil;
    }];
}
