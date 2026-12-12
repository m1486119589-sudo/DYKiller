// DKLiveLynxPillSettings.xm — 直播胶囊行位移与底栏让位追加两个滑条的设置项注册。

#import "DKKeys.h"
#import "DKLiveLynxPill.h"
#import "DKTabBarBackdrop.h"
#import "DKSettings.h"

%ctor {
    DKSettingsRegister(DKKeyLiveLynxPillOffset, ^AWESettingItemModel *{
        AWESettingItemModel *item = DKMakeAdjustSlider(
            DKKeyLiveLynxPillOffset,
            @"直播胶囊行上移",
            @"直播 tab 里「点击进入直播间」压在昵称上时，用它把胶囊那一行往上挪。0 pt 为抖音原位。",
            ^(__unused NSInteger value) {
                DKLiveLynxPillRefresh();
            });
        return DKSettingsWithInfo(
            item,
            @"实验性：按几何特征挑高度约 37pt、几乎满宽、位置最靠下的那一条 Lynx 子视图。"
            @"抖音改版后可能挑不到，挑不到时不做任何改动；探针的「直播预览」一节会打印挑中的视图地址。");
    });

    DKSettingsRegister(DKKeyOpaqueBarInset, ^AWESettingItemModel *{
        AWESettingItemModel *item = DKMakeAdjustSlider(
            DKKeyOpaqueBarInset,
            @"底栏让位追加",
            @"iOS 26 以下底栏不透明时，在「视频全屏」自动算出的让位量上再追加多少。",
            ^(__unused NSInteger value) {
                DKTabBarBackdropSetNeedsUpdate();
            });
        return DKSettingsWithInfo(
            item,
            @"只在没有玻璃底栏的系统上生效（iOS 26 以下）。0 pt 表示只用自动计算值；"
            @"文字仍被底栏压住时才往上加。");
    });
}
