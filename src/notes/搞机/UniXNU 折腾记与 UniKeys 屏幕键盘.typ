#import "/src/typst/blog.typ": *

#show: post.with(
  title: "借助AI，我参与了3k+star项目的贡献",
  tag: "搞机",
  date: "2026/12/21",
  desc: "与 UniXNU 结缘的这些天里，我看清了很多模型。",
)

#lead[
  与 UniXNU 结缘的这些天里，我看清了很多模型。
]

#specs(
  Feeling: [阴转棉花糖],
  Temperature: "19 -> -10 C",
  Date: "Oct - Dec / 26",
  About: "UniXNU / AI",
)

不太记得最初是从哪里看到UniXNU的了，我有拖延的毛病，所以经常会寄希望于创造一些工具来减轻自己的行动门槛。大约是在水月友希的ACE声库公测时，我有一次在床上使用MacBook Air进行扒谱和调参。用着触摸板反复画着粗糙的参数的我，当时十分想要一个能在屏幕上画参的笔。然而千呼万唤始出来，苹果发布了MacBook PROLED XDR，居然仍然不支持笔（#strike[当然，点立起来的屏幕已经够累了，在屏幕上用笔更是灾难]），这下便样衰了！

10月底，我了解到 #link("https://github.com/UniXNU/UniXNU")[UniXNU] 项目，通过修补苹果放出的部分 XNU 内核源码，将 iPadOS 移植到其他arm设备上。项目发起不久，已经有超过十几款正在推进中的设备仓库，而macOS也有一个仓库正在推进。我想这下好了，要是我也搞一台这些设备，然后刷入macOS，不就可以用ACE，在屏幕上画参了吗？

由于项目的发起者 sharky(#link("https://github.com/rponeawa")[\@rponeawa]) 使用的是 Xiaomi Pad 6S Pro，且官网唯一正在推进中的 macOS 仓库也是这台平板，我便购入了一台。

#fig(
  "Screenshot_2026-12-23-18-00-31-767_com.taobao.id.png",
  width: 50%,
)[闲鱼订单界面。12+256 的一台小米 Pad 6sPro，当时成交价在1k6～2k左右]

彼时大家使用的LLM还是6 Astra、opus5.5，DeepSeek 1017 也刚发布不久，由于其便宜、快速，于是成为了我的主力模型。当时我也刚参与实习，主要任务是每天拿着驾驶数据去打标，设计自动化LLM标注管线。DeepSeek 1017的代码编写能力，当时看来已经非常可用，在需求明确的情况下，能够实现一个神经网络结构或3D渲染器，也能够进行简单的3D建模。所以当时我几乎认为，开源社区已经解决了Agentic LLM 的问题，DS已经足够使用了。
  
我不会想到的是，在UniXNU上使用DS的实践，狠狠地打了我的脸。11月3日，我收到了我的小米平板，于是便开始clone仓库，进行Bootloader的解锁和macOS的刷写。

= UniXNU 的组织架构

UniXNU是以BSD协议开源的仓库。准确地来说，它是一个Arm通用的UEFI Bootloader+Darwin内核实现，通过将苹果放出的部分XNU源码进行补全，以及针对各设备进行驱动编写，使得基于Darwin（XNU）内核的iOS与macOS得以运行。

// 正东是飞梦的老前辈，在他的帮助下，我得以和浪隐波风一起组织起星韵一专的制作。我们也合作了两首词曲。在二专结束后，正东找到我，希望能合作创作他正在制作的独游OP。我固然十分欣喜，然而却一直担忧自己的创作力不足，两年间有写过几版初稿，却总是不满意。

= 把 6S Pro 上的 macOS 修到能日常用

刚刷上 #link("https://github.com/UniXNU/UniXNU-sheng")[UniXNU-sheng] 的时候，系统虽然已经能点亮进桌面，Adreno 740 的 Metal GPU 加速也跑起来了，但真拿来当主力平板用，各种细节坑还是挺多的。十一月到十二月这段时间断断续续修了不少，挑几个印象比较深的记一下：

== 1. 磁吸键盘 8 分钟断联：QTEE + UFS RPMB 鉴权

最开始最离谱的坑是官方磁吸键盘（Nanosic `WN8030` + `WN8012`）插上去能正常打字，但过大概七八分钟就突然彻底失灵，I2C 还在、加速度计和心跳保活也在，就是死活不上报按键 HID 了。

后来排查发现，键盘每次接入或复位后，MCU 会发一次 MiAuth 请求（`0x24 01 01`），之后每隔约 60 秒重试一次（`0x24 01 64`），一共 8 次。如果 8 次全都没收到有效响应，键盘固件就直接把 `0x05` 键盘 HID 报告锁死了。

最后在 #link("https://github.com/UniXNU/ShengUfs/pull/13")[ShengUfs\#13] 补了 UFS descriptor 读取和 RPMB W-LUN 的 SCSI hook，再配合 #link("https://github.com/UniXNU/UniXNU-sheng/pull/145")[UniXNU-sheng\#145] 走 QTEE `devauth` 完成鉴权，键盘终于不会用到一半罢工了。

== 2. 亮度调节、电池电量、蓝牙与账户体系

这几块之前也有不少小毛病，顺手一起清了：

- *背光控制*：`corebrightnessd` 之前认不出物理背光设备，在 #link("https://github.com/UniXNU/UniXNU/pull/319")[UniXNU\#319] 和 #link("https://github.com/UniXNU/UniXNU-sheng/pull/146")[UniXNU-sheng\#146] 里把物理平台状态报对之后，WindowServer 的系统亮度条总算能直接拉了。
- *电池读数*：修了非 PD 充电时的功率统计、双电量计原始容量以及 macOS `powerd` 的电量刷新（#link("https://github.com/UniXNU/UniXNU-sheng/pull/147")[UniXNU-sheng\#147]）。
- *KeyStore 与代码签名*：去掉了 macOS 上不该开的 iOS-only 全局 CS 强校验，补齐 `AppleCredentialManager` 和 per-user AKS 语义（#link("https://github.com/UniXNU/UniXNU/pull/317")[UniXNU\#317]、#link("https://github.com/UniXNU/UniXNU/pull/318")[UniXNU\#318]、#link("https://github.com/UniXNU/AppleKeyStoreState/pull/2")[AppleKeyStoreState\#2]）。
- *蓝牙*：对齐了 macOS Type 0 的 BLE 4.1–5.1 事件掩码（#link("https://github.com/UniXNU/QcaBluetooth/pull/6")[QcaBluetooth\#6]），后面还补了休眠静默状态下响应电源请求的修复（#link("https://github.com/UniXNU/UniXNU-sheng/pull/260")[UniXNU-sheng\#260]）。

== 3. 校园网 802.1X、AWDL/AirDrop 和 AV1 硬解

这周（12 月 20 日前后）又集中把日常刚需的三大块往前推了一步：

- *WPA2/WPA3-Enterprise (802.1X)*：教育网/校园网绕不开的东西。在 #link("https://github.com/UniXNU/Ath12kWifi/pull/24")[Ath12kWifi\#24] 和 #link("https://github.com/UniXNU/UniXNU-sheng/pull/261")[UniXNU-sheng\#261] 里接通了外部 EAP 认证路径——把 `eapolclient` 加进沙盒放行列表，让 macOS 原生 `eapolclient` 在数据口跑完 EAP 认证，再通过 `com.apple.wlan.authentication` 把拿到的 PMK 注入回 `wpa_supplicant` 完成四次握手。
- *AWDL / AirDrop 共存优化*：在 WCN7850 上跑 STA + AWDL 共存的时候，离频切换（ROC）经常错过 AWDL 时间槽开头。在 #link("https://github.com/UniXNU/Ath12kWifi/pull/25")[Ath12kWifi\#25] 和 #link("https://github.com/UniXNU/UniXNU-sheng/pull/262")[UniXNU-sheng\#262] 里加了 ROC 切换延迟的 EMA 估计与提前预发，处理了跨 5GHz 信道的 HWDP beacon 共存，并暴露了 `kern.unixnu_awdl_dp_mode` sysctl 方便调试。
- *QcomIris AV1 / VideoToolbox 硬解*：在 #link("https://github.com/UniXNU/QcomIris/pull/4")[QcomIris\#4] 里修掉了线性 NV12/P010 输出误下发 `HFI_PROP_UBWC_STRIDE_SCANLINE` 的问题，保留了 AV1 TD 顺序，并修了 macOS 27 `VtHost` 下 `IOSurface` 释放的坑。

#divider()

= UniKeys：脱离磁吸键盘之后的最后一块拼图

驱动修得七七八八之后，很快遇到一个很现实的问题：把磁吸键盘摘下来拿平板纯触控用的时候，macOS 自带的辅助功能键盘实在太难用了——单点、没多指、没候选词、还会抢焦点。

既然苹果不做触控屏 macOS，那就自己写一个。这就是 #link("https://github.com/witheredAd/UniKeys")[UniKeys]：一个 *100% 纯用户态、原生 AppKit / CoreGraphics* 写的 iPadOS 风格多指屏幕键盘，不依赖任何 kext，也不用关 SIP。

#fig(
  "unixnu-unikeys-candidates-dark.png",
  caption: "深色模式下通过 AXObserver 事件驱动拉取的实时中文 IME 候选词栏",
  wide: true,
)

#compare(
  "unixnu-unikeys-dark.png",
  "unixnu-unikeys-light.png",
  left-label: "Dark Mode",
  right-label: "Light Mode",
  caption: "自适应系统浅色 / 深色外观的 5 行 iPad Pro 键位与顶部快捷栏",
  wide: true,
)

== 几个实现起来比较有意思的点

+ *10 指原生 HID 多点触控引擎*：直接通过 `IOHIDManager` 读触控屏的原始多点上报（同时兼容标准 HID Digitizer 和 UniXNU 的紧凑 10 指 Report ID 3 快速路径），再配合配对的 `CGEventTap` 抑制系统把触控转成鼠标点击。这样双指快打、按住 `Shift` / `Cmd` 组合键都能稳稳触发，也不会把正在组字的中文输入法打断。
+ *事件驱动的实时 IME 候选词栏*：这部分折腾得最久。macOS 26/27 的原生输入法（`SCIM`、`TCIM` 等）候选窗改成了基于 `NSRemoteView` 的远程渲染，查 `AXWindows` 直接是空的。最后改成了纯用户态直接用 `AXObserver` 订阅 `IMKUICandidateListView` 的 `AXLayoutChanged` 和 `AXSelectedChildrenChanged` 事件，把候选词同步拉到 UniKeys 顶部做成大按钮，点一下直接走 `kAXPressAction` 上屏，同时保留了第三方 IMK 输入法（比如鼠须管）的回退路径。
+ *iPadOS 交互手感*：做了完整的 5 行 iPad Pro 键位、顶部快捷栏（`Esc` / 撤销 / 重做 / 剪切 / 复制 / 粘贴 / 全选）、下滑按键输入右上角次级符号，还有长按空格变触控板移光标。
+ *真物理 `Fn` 键与不抢焦点浮窗*：左下角 `🌐 fn` 键发的是真正的 `kVK_Function` + `kCGEventFlagMaskSecondaryFn`（绑定 `Fn` 呼出的语音输入或启动器都能正常认），切换输入法则单独放在右上角的 `🌐` 胶囊上。整个窗口用 Non-activating `NSPanel` 做，打字时不会抢走当前 App 的焦点，并且通过 `AXObserver` 监听输入框焦点自动弹出、点空白处或插上物理键盘时自动收起。

#aside("写在后面")[
  本页面原先由 Gemini 4 Neon 撰写，它写成了解决方案分享。然而现在找解决方案我为什么不去找 Neon 呢？从此，博客的意义再也不是分享技术了，#strike[我再也不要让 AI 写博客了]
]

#divider()

#repo(
  "witheredAd/UniKeys",
  desc: "Native iPadOS-style multi-touch on-screen keyboard for UniXNU macOS tablets",
  tag: "Obj-C++ · AppKit",
)
#repo(
  "UniXNU/UniXNU-sheng",
  desc: "UniXNU device support for Xiaomi Pad 6S Pro (sheng, SM8550)",
  tag: "UEFI · XNU",
)
#repo(
  "UniXNU/Ath12kWifi",
  desc: "WCN7850 Wi-Fi / 802.1X / AWDL driver for UniXNU",
  tag: "Driver · Wi-Fi",
)
#repo(
  "UniXNU/QcomIris",
  desc: "Qualcomm SM8550 Iris video codec & VideoToolbox driver",
  tag: "AV1 · VideoToolbox",
)
