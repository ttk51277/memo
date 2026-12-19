#import <Cocoa/Cocoa.h>
#import <AVFoundation/AVFoundation.h>

// 好狗狗：在真实桌面上弹出一个置顶小窗口，黑底白字，逐字打出「好狗狗」+ 落款「姐姐」

static NSString *const kMessage = @"好狗狗";
static NSString *const kSender  = @"姐姐";

@interface PopupView : NSView
@property (nonatomic, assign) NSInteger typedCount;
@property (nonatomic, assign) BOOL fromVisible;
@property (nonatomic, assign) NSInteger senderTyped;
@property (nonatomic, copy)   NSString *stamp;
@property (nonatomic, assign) BOOL cursorOn;
@end

@implementation PopupView

- (BOOL)isOpaque { return YES; }

- (void)drawRect:(NSRect)dirtyRect {
    [[NSColor blackColor] setFill];
    NSRectFill(self.bounds);

    // 内容区
    CGFloat padX = 30;
    CGFloat top = self.bounds.size.height - 34;

    // 留言正文：白色宋体/点阵感，带灰色硬投影
    NSFont *msgFont = [NSFont fontWithName:@"Songti SC" size:30];
    if (!msgFont) msgFont = [NSFont boldSystemFontOfSize:30];
    NSMutableParagraphStyle *ps = [[NSMutableParagraphStyle alloc] init];
    ps.alignment = NSTextAlignmentCenter;
    NSDictionary *shadowAttrs = @{
        NSFontAttributeName: msgFont,
        NSForegroundColorAttributeName: [NSColor colorWithWhite:0.27 alpha:1],
        NSParagraphStyleAttributeName: ps
    };
    NSDictionary *msgAttrs = @{
        NSFontAttributeName: msgFont,
        NSForegroundColorAttributeName: [NSColor whiteColor],
        NSParagraphStyleAttributeName: ps
    };

    NSString *shown = [kMessage substringToIndex:MIN((NSUInteger)self.typedCount, kMessage.length)];
    // 计算居中起点
    NSSize fullSize = [kMessage sizeWithAttributes:msgAttrs];
    CGFloat startX = (self.bounds.size.width - fullSize.width) / 2.0;
    NSPoint drawPt = NSMakePoint(startX, top - fullSize.height);

    // 阴影层
    [kMessage drawAtPoint:NSMakePoint(drawPt.x + 2, drawPt.y - 2) withAttributes:shadowAttrs];
    // 正文层
    [shown drawAtPoint:drawPt withAttributes:msgAttrs];

    // 方块光标
    if (self.cursorOn) {
        NSSize s = [shown sizeWithAttributes:msgAttrs];
        NSRect cur = NSMakeRect(drawPt.x + s.width + 3, drawPt.y + 2, 12, 26);
        [[NSColor whiteColor] setFill];
        NSRectFill(cur);
    }

    // 分隔虚线
    CGFloat sepY = drawPt.y - 16;
    [[NSColor colorWithWhite:0.2 alpha:1] setStroke];
    NSBezierPath *sep = [NSBezierPath bezierPath];
    sep.lineWidth = 1;
    CGFloat dash[2] = {3, 3};
    [sep setLineDash:dash count:2 phase:0];
    [sep moveToPoint:NSMakePoint(padX, sepY)];
    [sep lineToPoint:NSMakePoint(self.bounds.size.width - padX, sepY)];
    [sep stroke];

    // 落款行
    NSFont *labelFont = [NSFont fontWithName:@"Courier New" size:12];
    if (!labelFont) labelFont = [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular];
    NSDictionary *labelAttrs = @{
        NSFontAttributeName: labelFont,
        NSForegroundColorAttributeName: [NSColor colorWithWhite:0.6 alpha:1]
    };
    CGFloat rowY = sepY - 26;
    CGFloat x = padX + 4;
    NSString *label = @"FROM:";
    [label drawAtPoint:NSMakePoint(x, rowY) withAttributes:labelAttrs];
    NSSize ls = [label sizeWithAttributes:labelAttrs];
    x += ls.width + 8;

    if (self.fromVisible) {
        NSFont *nameFont = [NSFont fontWithName:@"Songti SC" size:15];
        if (!nameFont) nameFont = [NSFont boldSystemFontOfSize:15];
        NSDictionary *nameAttrs = @{
            NSFontAttributeName: nameFont,
            NSForegroundColorAttributeName: [NSColor whiteColor]
        };
        NSString *senderShown = [kSender substringToIndex:MIN((NSUInteger)self.senderTyped, kSender.length)];
        [senderShown drawAtPoint:NSMakePoint(x, rowY - 2) withAttributes:nameAttrs];
        NSSize ns = [senderShown sizeWithAttributes:nameAttrs];
        x += ns.width + 10;

        NSDictionary *stampAttrs = @{
            NSFontAttributeName: labelFont,
            NSForegroundColorAttributeName: [NSColor colorWithWhite:0.35 alpha:1]
        };
        [self.stamp drawAtPoint:NSMakePoint(x, rowY) withAttributes:stampAttrs];
    }
}

@end

@interface AppDelegate : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) NSPanel *panel;
@property (nonatomic, strong) PopupView *view;
@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, assign) BOOL finished;
@end

@implementation AppDelegate

- (void)beepFreq:(double)freq dur:(double)dur vol:(double)vol {
    // 用系统提示音兜底，保证一定有声音
    NSBeep();
}

- (void)playChime {
    // 两音节的“叮咚”
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        usleep(120000);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!self.finished) NSBeep();
        });
    });
    NSBeep();
}

- (void)startTyping {
    self.finished = NO;
    self.view.typedCount = 0;
    self.view.fromVisible = NO;
    self.view.senderTyped = 0;
    self.view.stamp = @"";
    self.view.cursorOn = YES;
    [self.view setNeedsDisplay:YES];

    __block NSInteger step = 0;
    // 每 150ms 敲一个字
    [NSTimer scheduledTimerWithTimeInterval:0.15 repeats:YES block:^(NSTimer *t) {
        if (step < (NSInteger)kMessage.length) {
            self.view.typedCount = step + 1;
            [self.view setNeedsDisplay:YES];
            step++;
            return;
        }
        [t invalidate];
        // 内容敲完，落款行亮起，开始敲“姐姐”
        self.view.fromVisible = YES;
        __block NSInteger s = 0;
        [NSTimer scheduledTimerWithTimeInterval:0.16 repeats:YES block:^(NSTimer *t2) {
            if (s < (NSInteger)kSender.length) {
                self.view.senderTyped = s + 1;
                [self.view setNeedsDisplay:YES];
                s++;
                return;
            }
            [t2 invalidate];
            NSDateFormatter *df = [[NSDateFormatter alloc] init];
            df.dateFormat = @"HH:mm:ss";
            self.view.stamp = [df stringFromDate:[NSDate date]];
            [self.view setNeedsDisplay:YES];
            self.finished = YES;
        }];
    }];
}

- (void)blinkCursor {
    self.view.cursorOn = !self.view.cursorOn;
    [self.view setNeedsDisplay:YES];
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    NSRect screen = [[NSScreen mainScreen] visibleFrame];
    CGFloat w = 360, h = 190;
    NSRect frame = NSMakeRect(screen.origin.x + screen.size.width - w - 40,
                              screen.origin.y + screen.size.height - h - 60,
                              w, h);

    NSPanel *panel = [[NSPanel alloc] initWithContentRect:frame
                                                styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable)
                                                  backing:NSBackingStoreBuffered
                                                    defer:NO];
    panel.title = @"新留言";
    panel.level = NSFloatingWindowLevel;   // 置顶
    panel.hidesOnDeactivate = NO;
    panel.releasedWhenClosed = NO;
    panel.backgroundColor = [NSColor blackColor];
    [panel setTitlebarAppearsTransparent:NO];
    [panel setAppearance:[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua]];

    PopupView *view = [[PopupView alloc] initWithFrame:NSMakeRect(0, 0, w, h)];
    view.wantsLayer = YES;
    panel.contentView = view;

    self.panel = panel;
    self.view = view;

    [panel makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];

    // 光标闪烁
    [NSTimer scheduledTimerWithTimeInterval:0.45 repeats:YES block:^(NSTimer *t) {
        [self blinkCursor];
    }];

    [self startTyping];

    // 点窗口任意处：重新播放
    NSClickGestureRecognizer *click = [[NSClickGestureRecognizer alloc] initWithTarget:self action:@selector(replay:)];
    [view addGestureRecognizer:click];
}

- (void)replay:(id)sender {
    NSBeep();
    [self startTyping];
}

- (void)applicationWillTerminate:(NSNotification *)note { }

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        app.activationPolicy = NSApplicationActivationPolicyRegular;
        AppDelegate *delegate = [[AppDelegate alloc] init];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
