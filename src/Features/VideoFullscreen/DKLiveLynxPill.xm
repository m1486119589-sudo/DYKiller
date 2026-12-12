// DKLiveLynxPill.xm — 直播 tab 的 Lynx 预览卡：「点击进入直播间」压住昵称时的手动位移。
//
// 这页的卡片由 Lynx 渲染（AWEFeedLiveMultiTabPreviewItemView → AnnieLiveBizAnnieXCardView →
// BDXLynxView → LynxView → 一叠 UILynxView），胶囊、昵称、观众数都在 Lynx 内部排版，
// 没有各自的 UIKit 视图可以精确挑。所以这里退一步：按几何特征挑「高度约 37pt、
// 几乎满宽、位置最靠下」的那一条 UILynxView，只对它叠一个竖直位移。
// 挑不到就什么都不做；offset 为 0 时清掉自己叠过的位移。

#import "DouyinHeaders.h"
#import "DKLiveLynxPill.h"
#import "DKAdjustRange.h"
#import "DKKeys.h"
#import "DKViewAdjust.h"
#import "DKUtils.h"
#import <objc/runtime.h>

// 胶囊行自身的几何特征：抖音在 428pt 宽下量到 {428, 36.67}。
static const CGFloat kDKPillHeightMin = 30.0;
static const CGFloat kDKPillHeightMax = 40.0;
static const CGFloat kDKPillWidthRatio = 0.85;
static const CGFloat kDKPillBottomWindow = 260.0;

static NSUInteger gDKSyncRuns = 0;
static NSUInteger gDKPillHits = 0;
static __weak UIView *gDKPickedView = nil;

static Class DKUILynxViewClass(void) {
    static Class cls;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cls = NSClassFromString(@"UILynxView"); });
    return cls;
}

static NSInteger DKLiveLynxPillOffset(void) {
    return DKAdjustValue(DKKeyLiveLynxPillOffset);
}

// 在 root 坐标系里挑候选，多条命中时取最靠下的那条。
static UIView *DKFindPillRow(UIView *root) {
    Class rowCls = DKUILynxViewClass();
    if (!rowCls || !root) return nil;

    CGFloat rootWidth = CGRectGetWidth(root.bounds);
    CGFloat rootHeight = CGRectGetHeight(root.bounds);
    if (rootWidth <= 0.0 || rootHeight <= 0.0) return nil;

    UIView *best = nil;
    CGFloat bestBottom = -CGFLOAT_MAX;

    NSMutableArray<UIView *> *pending = [NSMutableArray arrayWithObject:root];
    NSUInteger guard = 0;
    while (pending.count > 0 && guard++ < 4000) {
        UIView *node = pending.firstObject;
        [pending removeObjectAtIndex:0];
        if (node != root && [node isKindOfClass:rowCls]) {
            @try {
                CGRect rect = [node convertRect:node.bounds toView:root];
                CGFloat height = CGRectGetHeight(rect);
                CGFloat width = CGRectGetWidth(rect);
                CGFloat bottom = CGRectGetMaxY(rect);
                BOOL matched = height >= kDKPillHeightMin && height <= kDKPillHeightMax
                    && width >= rootWidth * kDKPillWidthRatio
                    && bottom >= rootHeight - kDKPillBottomWindow
                    && bottom <= rootHeight + 1.0
                    && node.hidden == NO && node.alpha > 0.05;
                if (matched && bottom > bestBottom) {
                    best = node;
                    bestBottom = bottom;
                }
            } @catch (__unused NSException *exception) {
            }
        }
        [pending addObjectsFromArray:node.subviews];
    }
    return best;
}

static void DKLiveLynxPillApply(UIView *root) {
    if (!root) return;

    NSInteger offset = DKLiveLynxPillOffset();
    UIView *target = DKFindPillRow(root);
    UIView *previous = gDKPickedView;

    if (previous && previous != target) {
        DKAdjustTransform(previous, CGAffineTransformIdentity);
        gDKPickedView = nil;
    }
    if (!target) return;

    if (offset == 0) {
        DKAdjustTransform(target, CGAffineTransformIdentity);
        return;
    }
    if (target != previous) gDKPillHits++;
    gDKPickedView = target;
    DKAdjustTransform(target, CGAffineTransformMakeTranslation(0.0, -(CGFloat)offset));
}

void DKLiveLynxPillSync(UIView *root) {
    gDKSyncRuns++;
    DKLiveLynxPillApply(root);
}

void DKLiveLynxPillRefresh(void) {
    for (UIWindow *window in UIApplication.sharedApplication.windows) {
        DKLiveLynxPillApply(window);
    }
}

NSString *DKLiveLynxPillStats(void) {
    UIView *picked = gDKPickedView;
    NSString *target = @"(未挑到)";
    if (picked) {
        target = [NSString stringWithFormat:@"%@ %p frame=%@ ty=%.1f",
                  NSStringFromClass(picked.class), picked,
                  NSStringFromCGRect(picked.frame), picked.transform.ty];
    }
    return [NSString stringWithFormat:@"胶囊行位移     = %ld pt · 布局跑=%lu 命中=%lu · 当前行=%@\n",
            (long)DKLiveLynxPillOffset(), (unsigned long)gDKSyncRuns,
            (unsigned long)gDKPillHits, target];
}

#pragma mark - 挂载点

// 直播 tab 的预览卡控制器；子卡片复用池是 AWEFeedLiveMultiTabPreviewItemView。
%hook AWELiveNewPreStreamViewController

- (void)viewDidLayoutSubviews {
    %orig;
    DKLiveLynxPillSync(self.view);
}

%end

%hook AWEFeedLiveMultiTabPreviewItemView

- (void)layoutSubviews {
    %orig;
    DKLiveLynxPillSync(self);
}

%end
