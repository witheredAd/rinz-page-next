#import "/src/typst/blog.typ": *

#show: post.with(
  title: "ZV-E10 暗房胶片 UI 重构记录",
  tag: "搞机",
  date: "2026/12/21",
  desc: "基于 nolan2628/ZVE10-Plugin 给一代 Sony ZV-E10 深度重构了一套暗房胶片美学机内 UI（Darkroom Film OS），顺手修掉了相机端 LVGL 触摸滚动卡死和渲染性能坑。",
)

#lead[
  一代 Sony ZV-E10 社区的开源插件 #link("https://github.com/nolan2628/ZVE10-Plugin")[nolan2628/ZVE10-Plugin] 功能已经非常顶了，但原版平铺的 6 宫格卡片风在这块 3 寸机背屏上总少了点相机的味道。看到理光 GR 社区的 #link("https://grlife.app")[GRLife Pro 2.0] 胶卷机内界面实在眼馋，手痒拉了个 `darkroom-film-ui` 分支，给一代 ZV-E10 重写了一套暗房胶片风格的 UI——*Darkroom Film OS*。
]

#specs(
  Camera: "Sony ZV-E10 Gen 1 (FW 2.02/2.03)",
  Canvas: "640×480 · RGBA4444 (4-bit/ch)",
  Engine: "LVGL v9.2 on ARMv7",
  Branch: "darkroom-film-ui",
)

#fig(
  "zve10-darkroom-hero.png",
  caption: "按 C1 呼出 Darkroom Film OS：35mm 胶卷筒轮播舞台（实机 640×480 叠加层效果）",
  wide: true,
)

== 四个标签页：按拍摄频次重新分层

原版 18 项核心功能全部完整保留，没有砍功能，主要是把平铺入口按使用频率重组成了 *胶片 → 质感 → 拍摄 → 设置* 四个大标签，按机身 `C1` 键默认直接呼出胶卷轮播舞台，按 `MENU` 键则像原厂菜单一样逐层返回、在主页直接退出。

#gallery(
  cols: 2,
  wide: true,
  caption: "四层暗房界面：胶片轮播 · 9 项质感微调 · 高频拍摄工具 · 机身与操控设置",
  ("zve10-darkroom-film.png", "① 胶片 · 35mm 胶卷筒轮播（56+ 预设）"),
  ("zve10-darkroom-texture.png", "② 质感 · 9 项实时微调与横向精密标尺"),
  ("zve10-darkroom-shoot.png", "③ 拍摄 · 安全快门 / 4.9K 10bit / 构图遮罩"),
  ("zve10-darkroom-settings.png", "④ 设置 · LCD 校色 / 5GHz Wi-Fi / 虚拟拨盘"),
)

- *胶片*：按品牌分类（`★收藏 / 索尼 / 富士 / 理光 / 电影 / 哈徕 / 松下 / 其他 / SD`），内置两套共 56+ 款胶片模拟并带中文风味短评，左右换卷、上下切品牌、按 `OK` 装入开拍，右上角随时一键回到「原机配方」。
- *质感*：2 列紧凑暗房网格直调强度、对比度、高光、阴影、褪色、饱和度、锐度、银盐颗粒与黑柔光晕，底栏横向标尺即时反馈，按 `OK` 单项归零。
- *拍摄 & 设置*：高频拍摄工具（安全快门、4.9K 超采 / 10bit 422、录像 AWB/AE 锁定、2.39:1 构图遮罩、伪色、姿势线稿引导、包围曝光、自定义快门音）归入「拍摄」；低频机身项（LCD 校色、中国区 5GHz Wi-Fi、180° 翻转自适应、跳过 S&Q、原厂 MENU/Fn 全触控、双击安全复位）收进「设置」。

#divider()

== 针对 ZV-E10 硬件边界的底层折腾

在电脑模拟器上看效果图是一回事，真推到一代 ZV-E10 的嵌入式 ARMv7 CPU 上跑又是另一回事。这台相机的屏幕叠加层非常苛刻：逻辑画布固定 `640×480`，LVGL 内部按 `ARGB8888` 软渲，flush 时必须强制量化成 Sony 的 *`RGBA4444`*（每通道只有 4-bit / 16 阶离散值）；不能搞模糊、投影和细腻渐变，否则色带直接糊成一团，CPU 也会当场拉满。

所以整套视觉直接按 RGBA4444 的色阶去选的暖黑暗房色板（`#110000` 画布、`#FFAA00` 琥珀金焦点、`#EE4433` 暗房红点缀，全容器 `shadow_width = 0`）。真机实测的时候还顺带挖出了好几个之前一直让人难受的底层问题，这次一起修掉了：

+ *触摸滑动冻屏（追帧风暴）*：以前在列表上拖着手指滑的时候，画面经常直接卡死不动，直到松手那一瞬间才猛地瞬移到终点。抓了下渲染时序才发现，LVGL 软渲完一帧重帧后，连续的触控 `MOVE` 事件会不断抢占，触发 Sony `WindowSystem` 的追帧风暴，导致合成器根本没机会把画面 Present 出去。后来在重帧结束后主动让出 `18ms` 的 Present 窗口，并在松手惯性滚动阶段维持 `16ms` 高频节拍（不再掉回 10 FPS），顺滑度直接上一个台阶。
+ *Blit 路径死代码与 4× 展开像素转换*：翻 `hal_canvas.c` 的时候发现原本的 `bulk_direct` 阈值判断有一段死代码，而且 `ARGB8888 → RGBA4444` 逐像素转换开销不小。把阈值修好、滚动列表改成不透明绘制，再把像素格式转换改成 4× 展开无分支循环，帧时间明显降下来了。
+ *缺字与双焦点框*：重新扫描了全部胶片名、中文短评和设置文案生成精简 CJK 4bpp 点阵字库，彻底消灭豆腐块；顺手也修了触控点击之后残留双焦点框的问题。

#callout("warning", title: "安全说明")[
  本插件仅支持第一代 Sony ZV-E10（固件 `2.02` / `2.03` 已实机验证，*不支持 ZV-E10 II*）。拔掉 SD 卡开机即 100% 原厂系统，卡根目录放空文件 `ZVP_OFF` 可临时停用，放 `ZVP_UNINSTALL` 开机一次即可无电脑彻底卸载。折腾前记得先备份 `/setting/kemco.txt`。
]

#aside("致敬与致谢")[
  本分支基于 #link("https://github.com/nolan2628/ZVE10-Plugin")[nolan2628/ZVE10-Plugin] 开发，暗房交互美学深受 #link("https://grlife.app")[GRLife Pro 2.0] 启发，底层能力也离不开索尼逆向社区各位大佬（`Sony-PMCA-RE`、`bionz-x-research`、`ZV-E10-5GHz-WiFi-Unlock` 等）的铺路。
]

#divider()

#repo(
  "witheredAd/ZVE10-Plugin (darkroom-film-ui)",
  url: "https://github.com/witheredAd/ZVE10-Plugin/tree/darkroom-film-ui",
  desc: "Darkroom Film OS 4-tab UI with 35mm canister carousel & LVGL perf fixes for Sony ZV-E10",
  tag: "C · LVGL · ARMv7",
)
