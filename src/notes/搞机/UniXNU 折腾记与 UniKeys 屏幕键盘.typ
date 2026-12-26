#import "/src/typst/blog.typ": *

#show: post.with(
  title: "借助AI，我参与了3k+star项目的贡献：26Q4 AI大事记",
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

Sharky 发起了该项目，并确立了这个项目的代码结构和推进路线。人类确定了研究方向后，具体的反汇编、驱动编写等全部由AI驱动。这是我第一次认真看待AI驱动的巨型仓库。那时 Opus5.5是最强的模型，而Sharky拥有极难获得的Claude Max订阅（#link("https://fuckdarioamodei.com/")[#strike[戳这里获取]]），很快建立起了项目的基本骨架，并在 Xiaomi Pad 6s Pro上跑起了iPadOS。

= 社会影响

我毫不怀疑，UniXNU的出现，是这个时代的一个标志性事件。其中一个重大影响是，苹果无限延期了XNU 27版本的开源。此前，苹果发布XNU代码的节奏很固定，历代XNU的源代码均在macOS/iOS大更新的三个月后发布。

另一个社会事件是，同期另一个AI驱动的XNU兼容项目HackiOS，频繁地在X上进行炒作，而其代码质量远低于UniXNU，且极度依赖从UniXNU仓库借鉴代码。翻看其 commit 历史，“参考自UniXNU”的说明和注释比比皆是。

还有一点是我在开发群里感受到的。说是开发群，其实更像是AI群，99%的内容不是在讨论系统的底层架构，而是在抱怨AI降智、中转站超时，在玩AI梗和嘲讽开源模型的能力。仅有的一点技术讨论，也几乎都是交流「如何使用AI」「如何设计自动管线」。群内大部分人是学生，甚至不是计算机专业的学生，但依然能借助AI极大地推进这个项目。我并不认为这是最合理的讨论氛围，但或许是我真的已不再年轻？这或许多少也是未来的技术讨论的一种趋势。

// 正东是飞梦的老前辈，在他的帮助下，我得以和浪隐波风一起组织起星韵一专的制作。我们也合作了两首词曲。在二专结束后，正东找到我，希望能合作创作他正在制作的独游OP。我固然十分欣喜，然而却一直担忧自己的创作力不足，两年间有写过几版初稿，却总是不满意。

#divider()

= UniKeys：AI一轮出的macOS触摸键盘

这确实是我遇到的一个痛点，我在平板上装macOS就是为了编写，否则我干嘛不去用我的mba呢。

于是我问Gemini：能不能不要这个磁吸键盘，做一个类似ipad的屏幕键盘？

Gemini（Worked for 12m）：「已部署。」

#fig("img-20261226-021632.png", width: 60%)

#fig(
  "unixnu-unikeys-candidates-dark.png",
)[实时中文 IME 候选词栏]

#compare(
  "unixnu-unikeys-dark.png",
  "unixnu-unikeys-light.png",
  left-label: "Dark Mode",
  right-label: "Light Mode",
  caption: "自适应系统浅色 / 深色外观的 5 行 iPad Pro 键位与顶部快捷栏",
)

我只好眩晕瘫坐。

= #strike[我们还剩下什么] 还有什么留给我们

26Q4，以Gemini Neon为开端，AI正式步入了一个「」的时代。我们只需写好需求，设计好自动测试管线，剩下的交给AI就好。也就是说，当前有价值的工作，已几乎转移到PM和测开这两个位置的职责上了。未来会怎么样？我不知道。

然而我们并不因使用某种AI而更加高贵，使用AI这一行为也因快速地普及而内卷，AI不会自发地帮助任何人动摇现有的权力结构。目前为止，我使用AI的方法与他人差异并不大，因此无有突出的成果，也是理所应当。

这是我的后Neon时代反思纪，我们并不可能因使用AI而高贵，真正的高贵，大约唯有成为自己。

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
