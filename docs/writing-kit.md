# 博客写作与排版工具库（Typst Library & Writing Kit）

本站点基于 **Astro 5 + Vue + Typst（原生 HTML 导出）** 构建，支持 `.typ`（推荐）、`.md`（Obsidian 同步）和 `.mdx` 三种格式共存，所有页面均在构建期编译为纯静态 HTML。

---

## 一、Typst 博客库（`/src/typst/blog.typ`）

在 `src/notes/<分类>/xxx.typ` 开头引入即可使用全部控件；同一套宏包同时适配 **网页 HTML 输出** 和 **Winc / Stencil Tern / PDF 本地预览**（`target() == "html"` 自动双目标分流，数学公式自动编译为原生 MathML）。

### 快速起手模板

```typst
#import "/src/typst/blog.typ": *

#show: post.with(
  title: "文章标题",
  tag: "DevNotes",
  date: "2026/12/22",
  desc: "一句话摘要，展示在首页目录和分享卡片中。",
)

#lead[
  一段带一点文学感的斜体衬线开场白。
]

#specs(
  Device: "Xiaomi Pad 6S Pro",
  Stack: "Rust · Typst",
  License: "MIT",
)

= 正文一

（注：Typst HTML 导出会自动把 `=` 映射为 `<h2>`、`==` 映射为 `<h3>`，正文一级章节直接写 `=` 即可。）

普通段落里可以直接写行内公式 $E = m c^2$、代码 `foo()`、链接 #link("https://example.com")[示例] 和 #strike[吐槽]。

#fig("demo.png", caption: "宽图展示", wide: true)

#divider()

#aside("写在后面")[
  轻量书页旁注或致谢。
]

#repo("witheredAd/tylina-bridge", desc: "UI-agnostic Rust bridge", tag: "Rust")
```

### 全部可用控件

- **`#post(title, tag, date, desc, published: true)`**：文章元信息注册（`<post-meta>`）+ HTML 模式自动启用 MathML 公式与 `<del>` 删除线；本地预览时自动应用干净的纸面排版。
- **`#lead[...]`**：文学斜体衬线导语 / 题记。
- **`#specs(Key: "Value", ...)`**：极客参数 / 规格速览条（命名参数直接写，无需 JSON 数组）。
- **`#fig(src, caption: none, width: auto, height: auto, wide: false, alt: none)`**：装裱级单图，同时支持 `#fig("demo.png", width: 55%)[图注]` 位置图注写法；相对路径自动映射到 `public/images/`；支持 `width: 55%` / `320pt` / `"400px"` 等比缩放（本地 Winc 预览内容栏宽已精确对齐线上 `700px = 525pt`，缩放比例 1:1 一致）；`wide: true` 在本地与线上均左右各扩 `45pt / 60px`。
  - 原生 `#image("/public/images/foo.png", width: 55%)` 与 `#figure(image(..., width: 55%), caption: [...])` 同样会自动保留缩放尺寸与居中装裱。
- **`#cols(columns: auto, gap: 10pt, wide: false, caption: none, valign: top, ..items)`**：通用多栏布局原语，可自由组合多个 `#fig`、原生 `#image` / `#figure` 或图文混排（2 项默认双栏，3 项默认三栏，4 项默认 2×2）：
  ```typst
  #cols(wide: true, caption: [深浅对比])[
    #fig("unixnu-unikeys-dark.png", caption: [Dark Mode])
  ][
    #fig("unixnu-unikeys-light.png", caption: [Light Mode])
  ]
  ```
- **`#compare(...)` / `#gallery(...)`**：基于 `#cols` + `#fig` 封装的快捷别名，同样支持 `width` 与 `wide`。
- **`#aside("注")[...]` / `#aside[...]`**：轻量书页旁注（无硬框、极细左线）。
- **`#callout("warning", title: "安全说明")[...]`**：无硬框柔雾 Callout（`note` / `tip` / `warning` / `danger` / `example`）。
- **`#repo(name, url: none, desc: none, tag: none)`**：极简 GitHub 项目名片（省略 `url` 时自动拼 `https://github.com/<name>`）。
- **`#divider()`**：文学三点分隔符（`·  ·  ·`）。
- **`#mark[...]`**：柔雾高亮。
- **`#frame[...]`**：复杂 Typst 绘图 / CeTZ 图表内联 SVG 兜底（网页模式调用 `html.frame`，本地预览透传）。

---

## 二、Obsidian Markdown（`.md`）与 `.mdx`

- 手机或 Obsidian 同步过来的 `.md` 笔记继续保持 100% 兼容：支持 `![[img.png]]`、`![[其他笔记]]`、`> [!note]`、`~~删除线~~`、`==高亮==`、`$...$` MathML 公式以及 ` ```typst ` 代码块。
- `.mdx` 笔记同样保留了全部同款 Vue 组件（`<Lead>` / `<Specs>` / `<Figure>` / `<Compare>` / `<Gallery>` / `<Aside>` / `<RepoCard>` / `<Divider />`）。
