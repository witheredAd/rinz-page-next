# 博客排版工具语言（Editorial Writing Kit）

`NoteView.vue` 已自动向所有 `.mdx` 笔记注入 `src/components/mdx/` 下的排版组件——**只需把笔记后缀设为 `.mdx`，即可直接写下面的标签（无需 `import`）**；纯 Obsidian 同步的 `.md` 笔记则继续保持零转义、100% 原生 Markdown 兼容（`![[img.png]]`、`> [!note]`、`~~删除线~~`、`==高亮==`、Typst/MathML 公式全支持）。

> 在 `<Lead>`、`<Aside>` 等容器标签内部写 Markdown 语法时，标签与正文之间**留一行空行**即可自动解析链接与行内代码。

---

## 1. `<Lead>` — 文学斜体导语 / 题记
适合放在文章最开头，用柔和的斜体衬线体替代厚重的 `[!note] 背景` 框：

```mdx
<Lead>
一段带一点散文感的开场白，支持正常的 Markdown 链接与 `行内代码`。
</Lead>
```

## 2. `<Specs>` — 极客参数速览条
适合硬件折腾、开源项目、实验环境速览，自动响应式分栏：

```mdx
<Specs items={[
  { label: 'Device', value: 'Xiaomi Pad 6S Pro (sheng)' },
  { label: 'Stack', value: 'Rust · AppKit · IOHIDManager' },
  { label: 'License', value: 'MIT' },
]} />
```

## 3. `<Figure>` — 装裱级单图（支持破栏宽图 `wide`）
自动从 `public/images/` 解析相对文件名，也支持完整 URL；加 `wide` 可在桌面端左右微破正文栏宽，适合界面展示或摄影大片：

```mdx
<Figure
  src="zve10-darkroom-hero.png"
  caption="按 C1 呼出的 35mm 胶卷轮播舞台"
  wide
/>
```

## 4. `<Compare>` — 双图并排对比
适合深色 / 浅色外观、改版前 / 改版后、直出 / 滤镜对比：

```mdx
<Compare
  left="unixnu-unikeys-dark.png"
  right="unixnu-unikeys-light.png"
  leftLabel="Dark Mode"
  rightLabel="Light Mode"
  caption="自适应系统外观"
  wide
/>
```

## 5. `<Gallery>` — 多图画廊网格（2 列或 3 列）
把多张界面截图或摄影作品收成规整画廊，避免竖向刷屏：

```mdx
<Gallery
  cols={2}
  wide
  caption="四层暗房界面总览"
  items={[
    { src: 'zve10-darkroom-film.png', caption: '① 胶片' },
    { src: 'zve10-darkroom-texture.png', caption: '② 质感' },
  ]}
/>
```

## 6. `<Aside>` — 轻量书页旁注 / 碎碎念
比 Obsidian Callout 更轻、无色块背景，适合补充注释、致谢或吐槽：

```mdx
<Aside label="注">
一段克制的补充说明或小吐槽。
</Aside>
```

## 7. `<RepoCard>` — 极简开源项目卡片
适合文章末尾优雅地列出相关 GitHub 仓库或参考链接：

```mdx
<RepoCard
  name="witheredAd/tylina-bridge"
  url="https://github.com/witheredAd/tylina-bridge"
  desc="UI-agnostic Rust bridge for native WYSIWYG Typst editing"
  tag="Rust · MIT"
/>
```

## 8. `<Divider />` — 文学三点分隔符（`·  ·  ·`）
在章节大转折处替代生硬横线：

```mdx
<Divider />
```

---

## 快速写作模板（项目复盘类）

```mdx
---
Published: 'True'
SpecTag: DevNotes
date: '2026/12/22'
desc: 一句话摘要，会展示在首页标题下方。
---

<Lead>
为什么突然想做这件事，以及它最后长成了什么样子。
</Lead>

<Specs items={[
  { label: 'Target', value: '...' },
  { label: 'Stack', value: '...' },
]} />

<Figure src="hero.png" caption="最终效果" wide />

## 正文一：核心设计

...

<Divider />

## 正文二：踩过的坑

...

<Aside label="写在后面">
一些还没做完的想法或致谢。
</Aside>

<RepoCard name="witheredAd/repo" url="https://github.com/witheredAd/repo" desc="..." tag="Rust" />
```
