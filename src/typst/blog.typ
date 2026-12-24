// Rin'z Lab — Dual-target Typst Blog Library (HTML SSG + Winc/Tern/PDF preview)
#import "/vite-plugins/rehype-typst-content/packages/mathyml/lib.typ" as mathyml
#import mathyml: to-mathml
#import mathyml.prelude:*

// --- 路径与尺寸转换工具 ---

#let _resolve-web-img(src) = {
  if src.starts-with("http://") or src.starts-with("https://") {
    src
  } else if src.starts-with("/public/") {
    src.slice(7)
  } else if src.starts-with("/") {
    src
  } else {
    "/images/" + src
  }
}

#let _img-web-src(img) = {
  let s = img.fields().at("source", default: none)
  if type(s) == str {
    _resolve-web-img(s)
  } else {
    none
  }
}

#let _resolve-local-img(src) = {
  if src.starts-with("/public/") {
    src
  } else if src.starts-with("/") {
    "/public" + src
  } else {
    "/public/images/" + src
  }
}

#let _is-remote(src) = src.starts-with("http://") or src.starts-with("https://")

/// 将 Typst 尺寸（ratio / length / relative / str）转为 CSS 长度
#let _dim-to-css(v) = {
  if v == auto or v == none {
    none
  } else if type(v) == str {
    v
  } else if type(v) == ratio or type(v) == length {
    repr(v)
  } else if type(v) == relative {
    if v.length == 0pt {
      repr(v.ratio)
    } else if v.ratio == 0% {
      repr(v.length)
    } else {
      "calc(" + repr(v.ratio) + " + " + repr(v.length) + ")"
    }
  } else {
    none
  }
}

/// 将用户传入的尺寸（含 "420px" / "60%" 字符串）转为 Typst 本地排版尺寸（1px = 0.75pt）
#let _dim-to-typst(v) = {
  if v == auto or v == none {
    auto
  } else if type(v) == str {
    let s = v.trim()
    if s.ends-with("%") {
      float(s.slice(0, -1)) * 1%
    } else if s.ends-with("px") {
      float(s.slice(0, -2)) * 0.75pt
    } else if s.ends-with("pt") {
      float(s.slice(0, -2)) * 1pt
    } else if s.ends-with("cm") {
      float(s.slice(0, -2)) * 1cm
    } else if s.ends-with("mm") {
      float(s.slice(0, -2)) * 1mm
    } else if s.ends-with("em") {
      float(s.slice(0, -2)) * 1em
    } else {
      auto
    }
  } else {
    v
  }
}

#let _frame-style(width, height) = {
  let parts = ()
  let css-w = _dim-to-css(width)
  let css-h = _dim-to-css(height)
  if css-w != none {
    parts.push("width: " + css-w)
  }
  if css-h != none {
    parts.push("height: " + css-h)
  }
  if parts.len() > 0 { parts.join("; ") } else { none }
}

#let _is-html() = {
  let fn = dictionary(std).at("target", default: none)
  fn != none and fn() == "html"
}

#let _html() = dictionary(std).at("html")

#let _html-figure(web-src, alt: "", caption: none, width: auto, height: auto, wide: false) = {
  let h = _html()
  let cls = if wide { "mdx-figure is-wide" } else { "mdx-figure" }
  let frame-style = _frame-style(width, height)
  let frame-attrs = if frame-style != none {
    (class: "figure-frame", style: frame-style)
  } else {
    (class: "figure-frame",)
  }
  let img-attrs = if height != auto and height != none {
    (src: web-src, alt: alt, loading: "lazy", style: "height: 100%; object-fit: contain;")
  } else {
    (src: web-src, alt: alt, loading: "lazy")
  }
  h.elem("figure", attrs: (class: cls))[
    #h.elem("div", attrs: frame-attrs)[
      #h.elem("img", attrs: img-attrs)
    ]
    #if caption != none {
      h.elem("figcaption", attrs: (class: "figure-caption"), caption)
    }
  ]
}

// --- 字体与本地预览样式常量 ---
// 网页正文栏宽为 700px (= 525pt)，字号 0.97rem (14.55px ≈ 10.9pt)，
// wide 宽图左右各扩 60px (= 45pt，总宽 820px = 615pt)。
// 本地预览采用 655pt 页宽 + 65pt 左右页边距，使内容栏宽精确对齐 525pt。
#let _page-width = 655pt
#let _page-margin-x = 65pt
#let _wide-outset = 45pt

#let _sans-font = ("Inter", "Source Han Sans SC", "Hiragino Sans GB")
#let _serif-font = ("Georgia", "Source Han Serif SC", "Songti SC")
#let _mono-font = ("SF Mono", "Menlo", "Source Han Sans SC")

#let _cjk-faux-italic(body) = {
  show regex("[\u{4e00}-\u{9fff}\u{3000}-\u{303f}\u{ff00}-\u{ffef}][，。、；：！？）》」】”’]?"): it => box(
    skew(ax: -12deg, it),
  )
  body
}

#let _wrap-wide(wide, body) = {
  if wide {
    pad(x: -_wide-outset, body)
  } else {
    body
  }
}

/// 文章模板：注入 <post-meta> 元信息并自动开启 HTML 下的 MathML 公式与图片缩放渲染
#let post(
  title: none,
  desc: "",
  date: none,
  tag: none,
  published: true,
  body,
) = {
  [#metadata((
    title: title,
    desc: desc,
    date: date,
    tag: tag,
    published: published,
  )) <post-meta>]

  context if _is-html() {
    let h = _html()
    show math.equation: to-mathml
    show strike: it => h.elem("del", it.body)
    show image: it => {
      let web = _img-web-src(it)
      if web != none {
        let fields = it.fields()
        let alt-text = fields.at("alt", default: "")
        let w = fields.at("width", default: auto)
        let h = fields.at("height", default: auto)
        _html-figure(
          web,
          alt: if alt-text != none { alt-text } else { "" },
          width: w,
          height: h,
        )
      } else {
        it
      }
    }
    show figure: it => {
      if it.body.func() == image {
        let web = _img-web-src(it.body)
        if web != none {
          let fields = it.body.fields()
          let alt-text = fields.at("alt", default: "")
          let w = fields.at("width", default: auto)
          let h = fields.at("height", default: auto)
          _html-figure(
            web,
            alt: if alt-text != none { alt-text } else { "" },
            caption: if it.caption != none { it.caption.body } else { none },
            width: w,
            height: h,
          )
        } else {
          it
        }
      } else {
        it
      }
    }
    body
  } else {
    set page(
      width: _page-width,
      height: 842pt,
      margin: (x: _page-margin-x, y: 56pt),
    )
    set text(
      font: _sans-font,
      lang: "zh",
      region: "cn",
      size: 10.9pt,
      fill: rgb("#2c3138"),
    )
    set par(leading: 0.9em, spacing: 1.25em)
    show heading.where(level: 1): it => block(above: 1.9em, below: 0.75em, text(
      font: _sans-font,
      size: 15.5pt,
      weight: "bold",
      tracking: -0.015em,
      fill: rgb("#16181c"),
      it.body,
    ))
    show heading.where(level: 2): it => block(above: 1.85em, below: 0.7em, text(
      font: _sans-font,
      size: 13.5pt,
      weight: "bold",
      tracking: -0.01em,
      fill: rgb("#16181c"),
      it.body,
    ))
    show heading.where(level: 3): it => block(above: 1.45em, below: 0.5em, text(
      font: _sans-font,
      size: 11pt,
      weight: "semibold",
      fill: rgb("#16181c"),
      it.body,
    ))
    show raw: set text(font: _mono-font)
    show raw.where(block: false): it => box(
      fill: rgb("#f2f4f7"),
      inset: (x: 4pt, y: 0pt),
      outset: (y: 2.5pt),
      radius: 3.5pt,
      text(size: 9pt, fill: rgb("#2c3a4b"), it),
    )
    show raw.where(block: true): it => block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      inset: 12pt,
      radius: 7pt,
      text(size: 9pt, fill: rgb("#2c3138"), it),
    )
    show link: it => underline(
      stroke: 0.65pt + rgb("#16181c3d"),
      offset: 2.8pt,
      text(fill: rgb("#16181c"), it),
    )
    show figure.caption: it => align(
      center,
      _cjk-faux-italic(text(font: _serif-font, style: "italic", size: 9pt, fill: rgb("#8b939d"))[#it.body]),
    )
    if title != none {
      block(below: 1.65em)[
        #if date != none or tag != none {
          grid(
            columns: (auto, 1fr),
            align: (left, right),
            text(font: _serif-font, style: "italic", size: 9.2pt, fill: rgb("#8b939d"))[← Index],
            text(font: _mono-font, size: 8.4pt, fill: rgb("#8b939d"))[
              #if tag != none { tag }
              #if tag != none and date != none { " · " }
              #if date != none { date.replace("/", ".") }
            ],
          )
          v(1.1em)
        }
        #set par(leading: 0.55em)
        #text(font: _sans-font, size: 21.5pt, weight: "bold", tracking: -0.02em, fill: rgb("#16181c"))[#title]
      ]
    }
    body
  }
}

/// 文学斜体衬线导语 / 题记
#let lead(body) = context {
  if _is-html() {
    _html().elem("div", attrs: (class: "mdx-lead"), body)
  } else {
    block(below: 1.8em)[
      #set text(font: _serif-font, style: "italic", weight: "light", fill: rgb("#586069"), size: 11.4pt)
      #set par(leading: 1.0em)
      #_cjk-faux-italic(body)
    ]
  }
}

/// 极客参数 / 规格速览条：#specs(Device: "6S Pro", SoC: "SM8550")
#let specs(..pairs) = context {
  let items = pairs.named().pairs()
  if _is-html() {
    let h = _html()
    h.elem("dl", attrs: (class: "mdx-specs"))[
      #for (k, v) in items {
        h.elem("div", attrs: (class: "spec-cell"))[
          #h.elem("dt", attrs: (class: "spec-label"), k)
          #h.elem("dd", attrs: (class: "spec-value"), [#v])
        ]
      }
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 8pt,
      inset: (x: 15pt, y: 13pt),
      above: 1.3em,
      below: 1.8em,
    )[
      #grid(
        columns: (1fr,) * calc.min(items.len(), 4),
        gutter: 12pt,
        ..items.map(((k, val)) => [
          #set par(leading: 0.72em)
          #text(font: _mono-font, size: 7.4pt, tracking: 0.05em, fill: rgb("#8b939d"), upper(k))
          #v(0.25em)
          #text(size: 9.4pt, weight: "medium", fill: rgb("#16181c"))[#val]
        ]),
      )
    ]
  }
}

/// 装裱级单图：支持 width / height 缩放、wide 破栏宽图，以及位置参数或命名参数图注
/// 用法：
///   #fig("demo.png", width: 60%, caption: [说明])
///   #fig("demo.png", width: 55%)[说明]
///   #fig("hero.png", wide: true, caption: [破栏大图])
#let fig(src, caption: none, alt: none, width: auto, height: auto, wide: false, ..rest) = context {
  let pos = rest.pos()
  let cap = if caption != none { caption } else if pos.len() > 0 { pos.at(0) } else { none }
  let alt-text = if alt != none {
    alt
  } else if type(cap) == str {
    cap
  } else {
    src
  }

  if _is-html() {
    _html-figure(
      _resolve-web-img(src),
      alt: alt-text,
      caption: cap,
      width: width,
      height: height,
      wide: wide,
    )
  } else {
    let tw = _dim-to-typst(width)
    let th = _dim-to-typst(height)
    let resolved-w = if tw == auto and th == auto { 100% } else { tw }
    _wrap-wide(wide, figure(
      if _is-remote(src) {
        block(width: resolved-w, fill: rgb("#f7f8fa"), inset: 12pt, radius: 6pt)[#src]
      } else {
        box(clip: true, radius: 7pt, image(_resolve-local-img(src), width: resolved-w, height: th))
      },
      caption: if cap != none { [#cap] } else { none },
    ))
  }
}

/// 通用多栏容器（可自由组合多个 #fig / #figure / #image 或任意内容）
/// 用法：
///   #cols(wide: true, caption: [对比])[
///     #fig("a.png", caption: [Dark])
///   ][
///     #fig("b.png", caption: [Light])
///   ]
///   #cols(columns: 2, wide: true, fig("a.png"), fig("b.png"), fig("c.png"), fig("d.png"))
#let cols(
  columns: auto,
  gap: 10pt,
  wide: false,
  caption: none,
  valign: top,
  ..items,
) = context {
  let cells = items.pos()
  let count = cells.len()
  let col-n = if columns != auto {
    columns
  } else if count == 3 {
    3
  } else if count >= 2 {
    2
  } else {
    1
  }

  if _is-html() {
    let h = _html()
    let cls = if wide { "mdx-cols is-wide" } else { "mdx-cols" }
    let css-gap = _dim-to-css(gap)
    let css-align = if valign == horizon {
      "center"
    } else if valign == bottom {
      "end"
    } else {
      "start"
    }
    let grid-style = "--cols: " + str(col-n) + "; --cols-gap: " + if css-gap != none { css-gap } else { "0.9rem" } + "; --cols-align: " + css-align
    h.elem("figure", attrs: (class: cls))[
      #h.elem("div", attrs: (class: "cols-grid", style: grid-style))[
        #for cell in cells {
          h.elem("div", attrs: (class: "cols-cell"), cell)
        }
      ]
      #if caption != none {
        h.elem("figcaption", attrs: (class: "cols-caption"), caption)
      }
    ]
  } else {
    let t-gap = _dim-to-typst(gap)
    _wrap-wide(wide, block(above: 1.4em, below: 1.6em, width: 100%)[
      #show figure: set block(above: 0pt, below: 0pt)
      #grid(
        columns: (1fr,) * col-n,
        gutter: if t-gap != auto { t-gap } else { 10pt },
        align: valign,
        ..cells,
      )
      #if caption != none {
        v(0.65em)
        align(
          center,
          _cjk-faux-italic(text(font: _serif-font, style: "italic", size: 9pt, fill: rgb("#8b939d"))[#caption]),
        )
      }
    ])
  }
}

/// 双图并排对比（#cols + #fig 的语义化快捷方式）
#let compare(
  left,
  right,
  left-label: none,
  right-label: none,
  caption: none,
  width: auto,
  wide: false,
) = cols(
  columns: 2,
  wide: wide,
  caption: caption,
  fig(left, caption: left-label, width: width),
  fig(right, caption: right-label, width: width),
)

#let _cols = cols

/// 多图画廊网格（#cols + #fig 的快捷方式）
#let gallery(cols: 2, caption: none, width: auto, wide: false, ..items) = {
  let children = items.pos().map(it => {
    if type(it) == array {
      fig(it.at(0), caption: if it.len() > 1 { it.at(1) } else { none }, width: width)
    } else if type(it) == dictionary {
      fig(
        it.src,
        caption: it.at("caption", default: none),
        width: it.at("width", default: width),
      )
    } else if type(it) == str {
      fig(it, width: width)
    } else {
      it
    }
  })
  _cols(columns: cols, wide: wide, caption: caption, ..children)
}

/// 轻量书页旁注：支持 #aside[内容] 或 #aside("注")[内容]
#let aside(..args) = context {
  let pos = args.pos()
  let label = if pos.len() >= 2 { pos.at(0) } else { args.named().at("label", default: none) }
  let body = if pos.len() >= 2 { pos.at(1) } else { pos.at(0) }

  if _is-html() {
    let h = _html()
    h.elem("aside", attrs: (class: "mdx-aside"))[
      #if label != none {
        h.elem("span", attrs: (class: "aside-label"), label)
      }
      #h.elem("div", attrs: (class: "aside-body"), body)
    ]
  } else {
    block(
      stroke: (left: 1.5pt + rgb("#d0d5dc")),
      inset: (left: 10pt, y: 2pt),
      below: 1em,
    )[
      #if label != none {
        _cjk-faux-italic(text(font: _serif-font, style: "italic", size: 9pt, fill: rgb("#8b939d"))[#label])
        linebreak()
      }
      #set text(font: _serif-font, style: "italic", weight: "light", size: 10pt, fill: rgb("#586069"))
      #_cjk-faux-italic(body)
    ]
  }
}

/// 无硬框柔雾 Callout：#callout("warning", title: "安全说明")[...]
#let callout(kind, title: none, body) = context {
  let k = lower(kind)
  let t = if title != none { title } else { upper(k.slice(0, 1)) + k.slice(1) }
  if _is-html() {
    let h = _html()
    h.elem("div", attrs: (class: "callout", data-callout: k))[
      #h.elem("div", attrs: (class: "callout-title"))[
        #h.elem("span", attrs: (class: "callout-title-text"), t)
      ]
      #h.elem("div", attrs: (class: "callout-content"), body)
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 8pt,
      inset: 12pt,
      below: 1em,
    )[
      #text(weight: "semibold", size: 9.8pt)[#t] \
      #body
    ]
  }
}

/// 极简开源项目卡片：#repo("witheredAd/UniKeys", desc: "...", tag: "AppKit")
#let repo(name, url: none, desc: none, tag: none) = context {
  let href = if url != none { url } else { "https://github.com/" + name }
  if _is-html() {
    let h = _html()
    h.elem("div", attrs: (class: "mdx-repo-wrap"))[
      #h.elem("a", attrs: (
        class: "mdx-repo",
        href: href,
        target: "_blank",
        rel: "noopener noreferrer",
      ))[
        #h.elem("div", attrs: (class: "repo-top"))[
          #h.elem("span", attrs: (class: "repo-name"), name)
          #h.elem("span", attrs: (class: "repo-right"))[
            #if tag != none {
              h.elem("span", attrs: (class: "repo-tag"), tag)
            }
            #h.elem("span", attrs: (class: "repo-arrow"), "↗")
          ]
        ]
        #if desc != none {
          h.elem("div", attrs: (class: "repo-desc"), desc)
        }
      ]
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 7pt,
      inset: 11pt,
      below: 0.65em,
    )[
      #link(href)[#text(font: _mono-font, size: 9.6pt, weight: "semibold", fill: rgb("#16181c"))[#name]]
      #if tag != none { h(1fr); text(font: _mono-font, size: 8.2pt, fill: rgb("#8b939d"))[#tag] }
      #if desc != none { linebreak(); v(0.2em); text(size: 9.2pt, fill: rgb("#586069"))[#desc] }
    ]
  }
}

/// 文学三点分隔符（· · ·）
#let divider() = context {
  if _is-html() {
    let h = _html()
    h.elem("div", attrs: (class: "mdx-divider", role: "separator"))[
      #h.elem("span", "·")
      #h.elem("span", "·")
      #h.elem("span", "·")
    ]
  } else {
    align(center, pad(y: 0.8em, text(fill: rgb("#8b939d"))[· #h(0.8em) · #h(0.8em) ·]))
  }
}

/// 高亮标记
#let mark(body) = context {
  if _is-html() {
    _html().elem("mark", body)
  } else {
    highlight(fill: rgb("#8caecc38"), body)
  }
}

/// 复杂排版/矢量图内联 SVG 兜底（如 CeTZ 图表）
#let frame(body) = context {
  if _is-html() {
    let h = _html()
    h.elem("div", attrs: (class: "typst-frame"), h.frame(body))
  } else {
    body
  }
}
