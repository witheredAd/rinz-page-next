#import "/src/typst/blog.typ": *

#show: post.with(
  title: "tylina-bridge 原生 Rust 编辑器 WYSIWYG Typst 折腾记",
  tag: "DevNotes",
  date: "2026/12/22",
  desc: "为了在纯 Rust 原生编辑器里直接所见即所得地写 Typst，抽了一个零 UI 依赖的 tylina-bridge，并一口气接进了 Winc 和 Stencil Tern 两个不同渲染架构的编辑器。",
)

#lead[
  之前在博客和 Obsidian 里已经全面切到 Typst 写公式和文档了，确实比 LaTeX 一堆反斜杠舒服太多。但每次在原生 Rust 编辑器里写 `.typ` 的时候，要么纯看源码、要么开个侧边栏预览，总差一口气。看到 #link("https://tylina.github.io/")[Tylina] 基于 `tylina-tinymist --serve` 做的 WYSIWYG 架构之后，干脆抽了一层零 UI 依赖的 Rust 桥接库，一口气接进了两款不同渲染路线的编辑器。
]

#specs(
  Crate: "tylina-bridge (Pure Rust)",
  Safety: "#![forbid(unsafe_code)]",
  Host1: "Winc · cpui-render (CPU)",
  Host2: "Stencil Tern · stencil-gfx (GPU)",
)

== 先看效果

=== Winc（`cpui-render` CPU 光栅化 + 无焦点内联源码透镜）

#fig(
  "tylina-winc-wysiwyg.png",
  caption: "Winc 里的原生 Typst WYSIWYG 视图：点到指令或公式上方浮出 Focusless Inline Source Lens",
  wide: true,
)

Winc 这边做了 WYSIWYG / Split / Source 三种模式切换。比较舒服的一点是加了个 *Focusless Inline Source Lens*：光标点到行内公式、块级公式或者 `#set` / `#let` 指令上时，直接在对应位置上方浮出源码条（比如图里的 `#set page(margin: 2cm)`），但不会打断当前的编辑焦点，改完直接实时重排。

=== Stencil Tern（`stencil-gfx` GPU 合成）

#fig(
  "tylina-tern-wysiwyg.png",
  caption: "Stencil Tern 左侧终端工作区 + 右侧 GPU 合成的原生 Typst WYSIWYG 页面",
  wide: true,
)

Tern 本身是带工作区和终端的 GPU 渲染终端/编辑器，接进去之后左边跑终端或 Coding Agent，右边直接用 GPU 渲染 `demo.typ` 的 WYSIWYG 页面，点上去就能直接打字、插公式、用中文输入法组字，还能随时切回源码视图。

#divider()

== `tylina-bridge` 的设计思路

最开始在 Tern 里先糊了一版原型，写着写着发现 Winc 也想要一套，而两边的 UI 底座完全不一样：

- *Winc* 用的是自研 `cpui-render` CPU 像素 blitter，要的是非预乘的 `StraightRgba8`；
- *Stencil Tern* 用的是 `stencil-ui` / `stencil-gfx` GPU 合成器，要的是预乘的 `PremulRgba8`。

如果各自维护一套 sidecar 协议和坐标换算逻辑，修一次 bug 得改两份代码，肯定会裂开。遂把公共部分彻底抽出来做成 #link("https://github.com/witheredAd/tylina-bridge")[tylina-bridge]：

- *零 UI 框架依赖*：只依赖 `png` 和 `serde_json`，开了 `#![forbid(unsafe_code)]`，通过一个事件循环唤醒闭包 `SidecarEngine::spawn(|| wake_ui())` 对接任意原生窗口框架。
- *可插拔后端 Trait（`TypstEngine`）*：当前默认实现 `SidecarEngine` 驱动外部 `tylina-tinymist --serve` 进程（自动按环境变量、同级目录、`/Applications/Tylina.app`、`~/.local/bin`、`PATH` 顺序查找），但接口层已经抽象干净，以后想换成进程内 Rust `typst` / `tinymist` 或者远程守护进程，编辑器 UI 层一行都不用改。
- *双像素格式输出*：直接按宿主渲染器要求解码成 `PixelFormat::StraightRgba8` 或 `PixelFormat::PremulRgba8`。
- *统一左上角坐标系*：`tylina-tinymist` 返回的光标、选区、IME preedit 框和元素包围盒是底对齐坐标，`tylina-bridge` 统一换算成标准的左上角 Typst pt 矩形，宿主拿过去乘一下缩放比就能画。
- *合并突发请求的 Worker 线程*：快速打字或者中文输入法疯狂吐 preedit 的时候，后台 worker 会把积压请求折叠，只编译和光栅化最新一版，防止渲染队列雪崩。

== 几个踩出来的细节

做 WYSIWYG 编辑器，最折磨人的往往不是“把页面画出来”，而是“光标、输入法和源码透镜别打架”：

+ *编译 generation 和光标查询 generation 分离*：今天刚修掉的一个坑（Winc 和 Tern 两边同步提交了 `separate compile and caret query generations`）。如果把编译版本号和光标/hit-test 查询版本号混在一起，快速移动光标或者刚输入完紧接着点击时，旧的编译结果和新的光标查询会互相顶掉，导致光标跳回旧位置或者闪烁。拆开之后稳了很多。
+ *不污染撤销栈的中文 IME 组字*：写了 `splice_preedit`，把正在输入的拼音/候选态临时拼进发给编译器的文档快照里做内联预览，但不动规范文档 buffer 和 Undo/Redo 历史。
+ *0 ms 纯 Rust 源码透镜扫描器（`find_source_lens`）*：为了在光标移到公式、行内代码、代码块或顶层 `#let` / `#set` / `#show` / `#import` 指令时立刻弹出源码透镜，直接写了个纯 Rust 词法扫描器，连还没敲完闭合分隔符的半截 `$...` 也能识别，不需要等 sidecar 往返。
+ *上下文感知换行（`smart_newline`）*：在 Typst 段落、列表、公式和代码块里按回车时，自动补齐对应语法缩进或列表前缀。

#aside("写在后面")[
  整个架构深受 #link("https://tylina.github.io/")[Tylina] 和 #link("https://github.com/Myriad-Dreamin/tinymist")[tinymist] 启发——再次感叹 MyriadDreamin 真是 Typst 生态的大神。`tylina-bridge` 目前以 MIT / Apache-2.0 双协议开源，仓库本身不包含外部 `tylina-tinymist` 二进制，运行时需要本地准备好对应 runtime。
]

#divider()

#repo(
  "witheredAd/tylina-bridge",
  desc: "UI-agnostic Rust bridge for native WYSIWYG Typst editing",
  tag: "Rust · MIT/Apache-2.0",
)
#repo(
  "witheredAd/Winc (feat/typst-wysiwyg)",
  url: "https://github.com/witheredAd/Winc/tree/feat/typst-wysiwyg",
  desc: "Native Typst WYSIWYG + Split + Focusless Source Lens on cpui-render",
  tag: "CPU Blitter",
)
#repo(
  "witheredAd/tern (feat/typst-wysiwyg)",
  url: "https://github.com/witheredAd/tern/tree/feat/typst-wysiwyg",
  desc: "Native GPU-composited Typst WYSIWYG inside Stencil Tern",
  tag: "GPU · stencil-gfx",
)
