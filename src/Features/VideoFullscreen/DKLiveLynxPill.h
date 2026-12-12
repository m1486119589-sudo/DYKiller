// DKLiveLynxPill.h — 直播 tab 的 Lynx 预览卡里「点击进入直播间」那一行的手动位移（实验性）。

#ifndef DKLiveLynxPill_h
#define DKLiveLynxPill_h

#import <UIKit/UIKit.h>

#ifdef __cplusplus
extern "C" {
#endif

/// 布局时按几何特征挑一行 Lynx 子视图并叠位移；offset 为 0 时清掉自己叠过的位移。
void DKLiveLynxPillSync(UIView *root);

/// 设置项改动后立即重算所有窗口。
void DKLiveLynxPillRefresh(void);

/// 挑中的视图地址、位移量与命中统计，供底栏探针输出。
NSString *DKLiveLynxPillStats(void);

#ifdef __cplusplus
}
#endif

#endif /* DKLiveLynxPill_h */
