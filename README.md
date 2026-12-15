# 像素禅 OS · Pixel Zen OS

一个以佛法为宗旨的像素风桌面操作系统（macOS 应用），由 **Swift** 与 **Objective-C** 混合编写。

> 一花一世界，一像素一净土。

## 运行

要求：macOS 13+，Xcode 14+（Swift 5.7+）。

```bash
# 在 macOS 终端中，进入本项目根目录
swift run PixelZenOS
```

或直接用 Xcode 打开 `Package.swift`，选择 `PixelZenOS` scheme 运行。

> 注意：本项目在 Windows 环境下编写，无法在本机编译验证；请按上述方式在 macOS 上首次构建。

## 内核与界面分工

**Objective-C（`PixelCore` 模块，`Sources/PixelCore/`）——内核与像素引擎**

- `PXCanvas`：纯软件像素光栅器（RGBA 帧缓冲、Bresenham 画线、圆、矩形、Bayer 4×4 抖动、精灵绘制、输出 `NSImage`）。
- `PXArt`：程序化像素艺术——抖动黄昏山水壁纸、7 个 16×16 图标（莲花、经卷、圆相、木鱼、念珠、坛城、法轮）、61×61 可腐蚀沙坛城。
- `PXKernel`：进程表与叠放式窗口管理器（打开/聚焦/关闭/拖拽、边界约束、Z 序、启动日志）。
- `PXKarma`：`NSUserDefaults` 持久化日课账本（功德、静坐分钟、诵经遍数、参案数、木鱼数、相续天数、今日功课）。
- `PXChime`：在内存中实时合成 WAV（木鱼“笃”声与五泛音钟声），通过 `NSSound` 播放。

**Swift（`PixelOS` 可执行目标，`Sources/PixelOS/`）——桌面外壳与应用**

- `AppDelegate` / `RootView`：AppKit 窗口承载 SwiftUI，启动日志画面 → 桌面。
- `KernelBridge` / `ZazenEngine`：对 ObjC 内核与账本的可观察桥接；禅坐计时在窗口关闭后仍继续运行。
- `AmbienceEngine`：Swift 实时合成的环境音 BGM——白噪声「雨声」与棕噪声「溪声」，经 `AVAudioEngine` 无缝循环播放；8 秒缓冲在生成时即保证首尾相接（白噪声按统计无缝、棕噪声线性去趋势），音量 10%–80% 可调。
- 像素风组件：`PixelButtonStyle`、`PixelProgressBar`、`PixelStatTile`、`PixelCheckbox`、`PixelIcon` 等（硬边、无圆角、墨/宣纸/朱砂/庙金/竹青配色、CRT 扫描线）。
- 桌面：顶栏（菜单、功德、相续、时钟）、抖动山水壁纸、可拖拽像素窗口、Dock 与运行指示、悬停提示。

## 应用（皆以佛法修行为主旨）

| 应用 | 说明 |
| --- | --- |
| 禅坐 | 1/5/10/20 分钟计时，4-2-6 呼吸引导环（吸气·屏息·呼气），莲花图标，完成奖励功德；每分钟功德 +2 |
| 经藏 | 十三部选读：《般若心经》《无常偈》《缘起偈》《金刚四句》《菩提偈》《七佛通戒》《八大人觉》《四弘誓愿》《回向偈》《缘起法》《华严偈》《耳根圆通》《三皈依》；诵毕功德 +3 |
| 公案 | 赵州狗子、庭前柏树子、吃茶去、只手之声、本来面目、一击忘所知；“参一参”揭示体会，首次功德 +5 |
| 木鱼 | 点击敲击、功德 +1 飘字、今日/累计/功德统计、听一声钟 |
| 日课 | 今日四项功课（静坐·诵经·行善·感恩）清单，每项 +10；六项修行统计；功德/相续持久化 |
| 沙坛城 | 成住坏空循环：沙坛城逐粒散去的像素腐蚀动画（ObjC 生成） |
| 关于 | 系统信息、宗旨与回向 |

另有全局 **环境音 BGM**（非独立窗口）：顶栏「环境音」按钮在 静 → 雨声（白噪声）→ 溪声（棕噪声）之间循环切换；禅坐窗口内亦可选择模式并增减音量。悬停按钮可见禅语提示：雨声「白噪声如夜雨 · 掩却尘嚣」，溪声「溪声便是广长舌」，静音「万籁俱寂 · 反闻闻自性」。

## 目录结构

```
Package.swift
Sources/
  PixelCore/
    include/        PixelCore.h, PXCanvas.h, PXArt.h, PXKernel.h, PXKarma.h, PXChime.h, module.modulemap
    PXCanvas.m  PXArt.m  PXKernel.m  PXKarma.m  PXChime.m
  PixelOS/
    main.swift  AppDelegate.swift  RootView.swift  BootView.swift
    DesktopView.swift  PixelWindowView.swift  ZazenEngine.swift  KernelBridge.swift
    AmbienceEngine.swift  Theme.swift  PixelWidgets.swift
    ZazenAppView.swift  SutraAppView.swift  KoanAppView.swift
    WoodenFishAppView.swift  KarmaAppView.swift  SandAppView.swift  AboutAppView.swift
```

## 说明

- 所有“功德”只是随喜式的修行记录，不是竞技分数；原文：`功德不在多少，只在当下一念觉照。`
- 修行数据保存在本机 `UserDefaults`（键前缀 `px.karma.`），删除应用偏好即可重置。
- 音声完全由代码合成，无任何外部音频素材；其它视觉元素也均为代码生成，无图片资源文件。
