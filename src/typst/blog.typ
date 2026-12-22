// Rin'z Lab — Dual-target Typst Blog Library (HTML SSG + Winc/Tern/PDF preview)
#import "/vite-plugins/rehype-typst-content/packages/mathyml/lib.typ" as mathyml
#import mathyml: to-mathml
#import mathyml.prelude:*

#let _resolve-web-img(src) = {
  if src.starts-with("http://") or src.starts-with("https://") or src.starts-with("/") {
    src
  } else {
    "/images/" + src
  }
}

#let _resolve-local-img(src) = {
  if src.starts-with("/") {
    "/public" + src
  } else {
    "/public/images/" + src
  }
}

#let _is-remote(src) = src.starts-with("http://") or src.starts-with("https://")

/// 文章模板：注入 <post-meta> 元信息并自动开启 HTML 下的 MathML 公式渲染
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

  context if target() == "html" {
    show math.equation: to-mathml
    show strike: it => html.elem("del", it.body)
    body
  } else {
    set page(margin: (x: 2.2cm, y: 2.2cm))
    set text(font: ("Inter", "PingFang SC", "Noto Sans CJK SC"), size: 10.5pt, fill: rgb("#16181c"))
    set par(leading: 0.85em, spacing: 1.15em)
    if title != none {
      block(below: 1.2em)[
        #if date != none or tag != none {
          text(size: 8.5pt, fill: rgb("#8b939d"))[
            #if tag != none { tag }
            #if tag != none and date != none { " · " }
            #if date != none { date }
          ]
          v(0.3em)
        }
        #text(size: 18pt, weight: "semibold")[#title]
      ]
    }
    body
  }
}

/// 文学斜体衬线导语 / 题记
#let lead(body) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "mdx-lead"), body)
  } else {
    block(below: 1.4em)[
      #set text(style: "italic", fill: rgb("#586069"), size: 11pt)
      #body
    ]
  }
}

/// 极客参数 / 规格速览条：#specs(Device: "6S Pro", SoC: "SM8550")
#let specs(..pairs) = context {
  let items = pairs.named().pairs()
  if target() == "html" {
    html.elem("dl", attrs: (class: "mdx-specs"))[
      #for (k, v) in items {
        html.elem("div", attrs: (class: "spec-cell"))[
          #html.elem("dt", attrs: (class: "spec-label"), k)
          #html.elem("dd", attrs: (class: "spec-value"), [#v])
        ]
      }
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 6pt,
      inset: 10pt,
      below: 1.2em,
    )[
      #grid(
        columns: (1fr,) * calc.min(items.len(), 4),
        gutter: 10pt,
        ..items.map(((k, v)) => [
          #text(size: 7.5pt, fill: rgb("#8b939d"), upper(k)) \
          #text(size: 9.5pt, weight: "medium")[#v]
        ]),
      )
    ]
  }
}

/// 装裱级单图（支持 wide 破栏宽图，自动解析 public/images/）
#let fig(src, caption: none, alt: none, wide: false) = context {
  if target() == "html" {
    let cls = if wide { "mdx-figure is-wide" } else { "mdx-figure" }
    let alt-text = if alt != none { alt } else if caption != none { caption } else { src }
    html.elem("figure", attrs: (class: cls))[
      #html.elem("div", attrs: (class: "figure-frame"))[
        #html.elem("img", attrs: (
          src: _resolve-web-img(src),
          alt: alt-text,
          loading: "lazy",
        ))
      ]
      #if caption != none {
        html.elem("figcaption", attrs: (class: "figure-caption"), caption)
      }
    ]
  } else {
    figure(
      if _is-remote(src) {
        block(fill: rgb("#f7f8fa"), inset: 12pt, radius: 6pt)[#src]
      } else {
        image(_resolve-local-img(src), width: 100%)
      },
      caption: if caption != none { text(size: 8.5pt, style: "italic", fill: rgb("#8b939d"))[#caption] } else { none },
    )
  }
}

/// 双图并排对比（深色/浅色、改版前/后）
#let compare(
  left,
  right,
  left-label: none,
  right-label: none,
  caption: none,
  wide: false,
) = context {
  if target() == "html" {
    let cls = if wide { "mdx-compare is-wide" } else { "mdx-compare" }
    html.elem("figure", attrs: (class: cls))[
      #html.elem("div", attrs: (class: "compare-grid"))[
        #html.elem("div", attrs: (class: "compare-side"))[
          #html.elem("div", attrs: (class: "side-frame"))[
            #html.elem("img", attrs: (
              src: _resolve-web-img(left),
              alt: if left-label != none { left-label } else { left },
              loading: "lazy",
            ))
          ]
          #if left-label != none {
            html.elem("span", attrs: (class: "side-label"), left-label)
          }
        ]
        #html.elem("div", attrs: (class: "compare-side"))[
          #html.elem("div", attrs: (class: "side-frame"))[
            #html.elem("img", attrs: (
              src: _resolve-web-img(right),
              alt: if right-label != none { right-label } else { right },
              loading: "lazy",
            ))
          ]
          #if right-label != none {
            html.elem("span", attrs: (class: "side-label"), right-label)
          }
        ]
      ]
      #if caption != none {
        html.elem("figcaption", attrs: (class: "compare-caption"), caption)
      }
    ]
  } else {
    figure(
      grid(
        columns: (1fr, 1fr),
        gutter: 8pt,
        [
          #if not _is-remote(left) { image(_resolve-local-img(left), width: 100%) }
          #if left-label != none { align(center, text(size: 8pt, fill: rgb("#8b939d"))[#left-label]) }
        ],
        [
          #if not _is-remote(right) { image(_resolve-local-img(right), width: 100%) }
          #if right-label != none { align(center, text(size: 8pt, fill: rgb("#8b939d"))[#right-label]) }
        ],
      ),
      caption: if caption != none { text(size: 8.5pt, style: "italic", fill: rgb("#8b939d"))[#caption] } else { none },
    )
  }
}

/// 多图画廊网格：#gallery(cols: 2, wide: true, ("a.png", "图一"), ("b.png", "图二"))
#let gallery(cols: 2, caption: none, wide: false, ..items) = context {
  let raw-items = items.pos()
  let parsed = raw-items.map(it => {
    if type(it) == array {
      (src: it.at(0), caption: if it.len() > 1 { it.at(1) } else { none })
    } else if type(it) == dictionary {
      (src: it.src, caption: it.at("caption", default: none))
    } else {
      (src: it, caption: none)
    }
  })

  if target() == "html" {
    let cls = if wide { "mdx-gallery is-wide" } else { "mdx-gallery" }
    html.elem("figure", attrs: (class: cls))[
      #html.elem("div", attrs: (class: "gallery-grid", style: "--cols: " + str(cols)))[
        #for item in parsed {
          html.elem("div", attrs: (class: "gallery-cell"))[
            #html.elem("div", attrs: (class: "cell-frame"))[
              #html.elem("img", attrs: (
                src: _resolve-web-img(item.src),
                alt: if item.caption != none { item.caption } else { item.src },
                loading: "lazy",
              ))
            ]
            #if item.caption != none {
              html.elem("span", attrs: (class: "cell-caption"), item.caption)
            }
          ]
        }
      ]
      #if caption != none {
        html.elem("figcaption", attrs: (class: "gallery-caption"), caption)
      }
    ]
  } else {
    figure(
      grid(
        columns: (1fr,) * cols,
        gutter: 8pt,
        ..parsed.map(item => [
          #if not _is-remote(item.src) { image(_resolve-local-img(item.src), width: 100%) }
          #if item.caption != none { align(center, text(size: 8pt, fill: rgb("#8b939d"))[#item.caption]) }
        ]),
      ),
      caption: if caption != none { text(size: 8.5pt, style: "italic", fill: rgb("#8b939d"))[#caption] } else { none },
    )
  }
}

/// 轻量书页旁注：支持 #aside[内容] 或 #aside("注")[内容]
#let aside(..args) = context {
  let pos = args.pos()
  let label = if pos.len() >= 2 { pos.at(0) } else { args.named().at("label", default: none) }
  let body = if pos.len() >= 2 { pos.at(1) } else { pos.at(0) }

  if target() == "html" {
    html.elem("aside", attrs: (class: "mdx-aside"))[
      #if label != none {
        html.elem("span", attrs: (class: "aside-label"), label)
      }
      #html.elem("div", attrs: (class: "aside-body"), body)
    ]
  } else {
    block(
      stroke: (left: 1.5pt + rgb("#d0d5dc")),
      inset: (left: 10pt, y: 2pt),
      below: 1em,
    )[
      #if label != none {
        text(size: 8.5pt, style: "italic", fill: rgb("#8b939d"))[#label]
        linebreak()
      }
      #set text(size: 9.5pt, fill: rgb("#586069"))
      #body
    ]
  }
}

/// 无硬框柔雾 Callout：#callout("warning", title: "安全说明")[...]
#let callout(kind, title: none, body) = context {
  let k = lower(kind)
  let t = if title != none { title } else { upper(k.slice(0, 1)) + k.slice(1) }
  if target() == "html" {
    html.elem("div", attrs: (class: "callout", data-callout: k))[
      #html.elem("div", attrs: (class: "callout-title"))[
        #html.elem("span", attrs: (class: "callout-title-text"), t)
      ]
      #html.elem("div", attrs: (class: "callout-content"), body)
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 6pt,
      inset: 10pt,
      below: 1em,
    )[
      #text(weight: "semibold", size: 9.5pt)[#t] \
      #body
    ]
  }
}

/// 极简开源项目卡片：#repo("witheredAd/UniKeys", desc: "...", tag: "AppKit")
#let repo(name, url: none, desc: none, tag: none) = context {
  let href = if url != none { url } else { "https://github.com/" + name }
  if target() == "html" {
    html.elem("div", attrs: (class: "mdx-repo-wrap"))[
      #html.elem("a", attrs: (
        class: "mdx-repo",
        href: href,
        target: "_blank",
        rel: "noopener noreferrer",
      ))[
        #html.elem("div", attrs: (class: "repo-top"))[
          #html.elem("span", attrs: (class: "repo-name"), name)
          #html.elem("span", attrs: (class: "repo-right"))[
            #if tag != none {
              html.elem("span", attrs: (class: "repo-tag"), tag)
            }
            #html.elem("span", attrs: (class: "repo-arrow"), "↗")
          ]
        ]
        #if desc != none {
          html.elem("div", attrs: (class: "repo-desc"), desc)
        }
      ]
    ]
  } else {
    block(
      width: 100%,
      fill: rgb("#f7f8fa"),
      radius: 6pt,
      inset: 9pt,
      below: 0.6em,
    )[
      #link(href)[*#name*]
      #if tag != none { h(1fr); text(size: 8pt, fill: rgb("#8b939d"))[#tag] }
      #if desc != none { linebreak(); text(size: 9pt, fill: rgb("#586069"))[#desc] }
    ]
  }
}

/// 文学三点分隔符（· · ·）
#let divider() = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "mdx-divider", role: "separator"))[
      #html.elem("span", "·")
      #html.elem("span", "·")
      #html.elem("span", "·")
    ]
  } else {
    align(center, pad(y: 0.8em, text(fill: rgb("#8b939d"))[· #h(0.8em) · #h(0.8em) ·]))
  }
}

/// 高亮标记
#let mark(body) = context {
  if target() == "html" {
    html.elem("mark", body)
  } else {
    highlight(fill: rgb("#8caecc38"), body)
  }
}

/// 复杂排版/矢量图内联 SVG 兜底（如 CeTZ 图表）
#let frame(body) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "typst-frame"), html.frame(body))
  } else {
    body
  }
}
