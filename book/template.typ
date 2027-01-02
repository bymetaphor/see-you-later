// "Chapters 136–141", counted from the headings.
#let chapter-range(first) = context [Chapters #first–#(first + query(heading).len() - 1)]

// Fills in the cover settings. A plain file name means a small image below the title.
#let cover-options(cover) = {
  if cover == none { return none }
  if type(cover) == str { cover = (image: cover) }
  let options = (image: none, layout: "below", width: 100%, opacity: 100%, ink: none) + cover
  assert(options.layout in ("below", "full"), message: "cover layout must be \"below\" or \"full\"")
  options
}

// web
#let web(title: "", version: "", author: "", subtitle: "", range: [], credit: [], cover: none, pdf: "", url: "", repo: "", body) = {
  let el(tag, body, ..attrs) = html.elem(tag, attrs: attrs.named(), body)

  show heading.where(level: 1): it => el("h2", {
    el("small", [Chapter #counter(heading).display()])
    it.body
  })

  let description = subtitle + ". An alternative ending by " + author + "."
  let meta(..attrs) = el("meta", none, ..attrs)

  // The head is written by hand so that shared links show a preview.
  html.html(lang: "en", {
    html.head({
      meta(charset: "utf-8")
      meta(name: "viewport", content: "width=device-width, initial-scale=1")
      el("title", title)
      meta(name: "description", content: description)
      meta(name: "author", content: author)
      meta(property: "og:type", content: "book")
      meta(property: "og:title", content: title)
      meta(property: "og:description", content: description)
      meta(property: "og:url", content: url)
      // Rendered from the title page by the workflows, see card.typ.
      meta(property: "og:image", content: url + "preview.png")
      meta(property: "og:image:width", content: "1200")
      meta(property: "og:image:height", content: "630")
      meta(property: "og:image:alt", content: "Cover of " + title)
      meta(name: "twitter:card", content: "summary_large_image")
      el("style", read("style.css"))
    })
    html.body({
      let full = cover != none and cover.layout == "full"
      let header-attrs = (:)
      if cover != none {
        let style = "--cover-width:" + repr(cover.width) + ";--cover-opacity:" + repr(cover.opacity)
        if cover.ink != none { style += ";--cover-ink:" + cover.ink.to-hex() }
        header-attrs.style = style
        header-attrs.class = "cover-" + cover.layout + if cover.ink != none { " cover-ink" } else { "" }
      }
      let picture = if cover != none {
        // `image` embeds the file, so it also shows in the `typst watch` preview.
        el("div", class: "cover", image(cover.image, alt: "Cover of " + title))
      }

      el("header", ..header-attrs, {
        if full { picture }
        el("h1", title)
        el("p", subtitle)
        el("p", range)
        if not full { picture }
        el("p", class: "author", author)
        el("p", class: "credit", credit)
        el("a", href: pdf, download: "", "Download PDF")
    })
    outline(title: none)
    el("main", body)
    el("footer", {
      el("a", href: repo + "/releases", [Version #version])
      el("a", href: pdf, download: "", "Download PDF")
      el("a", href: repo, "Edit on GitHub")
    })
    })
  })
}

// pdf
#let print(title: "", version: "", author: "", subtitle: "", range: [], credit: [], cover: none, running-head: "", body) = {
  let caps(body) = text(size: 9pt, tracking: 0.14em, upper(body))

  set text(font: "Libertinus Serif", size: 11pt)
  set par(justify: true, leading: 0.68em, spacing: 0.68em,
    first-line-indent: (amount: 1.4em, all: false))
  set page(width: 5.5in, height: 8.5in,
    margin: (inside: 0.8in, outside: 0.65in, top: 0.85in, bottom: 0.8in))

  // Title page
  // Opacity is a sheet of white laid over the image.
  let picture(fit) = {
    image(cover.image, width: 100%, height: 100%, fit: fit)
    place(top + left, rect(width: 100%, height: 100%, fill: white.transparentize(cover.opacity)))
  }
  let full = cover != none and cover.layout == "full"
  page(background: if full { picture("cover") }, align(center, {
    set text(fill: cover.ink) if cover != none and cover.ink != none
    v(1.6in)
    text(size: 30pt, title)
    v(0.5em)
    line(length: 1.2in, stroke: 0.5pt + if cover != none and cover.ink != none { cover.ink } else { black })
    v(0.5em)
    caps(subtitle)
    v(0.2em)
    caps(range)
    if cover == none or full { v(1fr) } else {
      // The image takes whatever height is left on the page.
      block(height: 1fr, width: 100%, inset: (y: 1.5em),
        align(center, box(width: cover.width, height: 100%, picture("contain"))))
    }
    caps(author)
    v(0.6em)
    text(size: 9pt, style: "italic", credit)
    v(0.2em)
    text(size: 9pt, [Version #version])
  }))

  // Contents
  v(0.9in)
  align(center, caps[Contents])
  v(2em)
  show outline.entry: it => link(it.element.location(), block(below: 1.1em, {
    box(width: 2.6em, it.prefix())
    it.element.body
    box(width: 1fr, inset: (x: 0.6em), it.fill)
    it.page()
  }))
  outline(title: none)

  // Chapters
  set page(
    header: context {
      let p = here().page()
      let opens = query(heading).any(h => h.location().page() == p)
      let before = query(heading.where(level: 1).before(here()))
      if not opens and before.len() > 0 {
        align(center, caps(if calc.even(p) { running-head } else { before.last().body }))
      }
    },
    footer: context align(center, text(size: 9.5pt, counter(page).display())),
  )
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    v(0.9in)
    block(width: 100%, below: 2.6em, align(center, {
      set par(first-line-indent: 0pt, justify: false)
      caps[Chapter #counter(heading).display()]
      v(0.2em)
      text(size: 21pt, weight: "regular", it.body)
    }))
  }
  body
}

// Entry point
#let book(
  title: "", version: "", author: "", subtitle: "", credit: [],
  running-head: "", first-chapter: 1, cover: none, pdf: "", url: "", repo: "", body,
) = {
  set document(title: title, author: author)
  set text(lang: "en", region: "US")
  set heading(numbering: "1")

  let cover = cover-options(cover)
  let args = (title: title, version: version, author: author, subtitle: subtitle,
    range: chapter-range(first-chapter), credit: credit, cover: cover)
  let chapters = { counter(heading).update(first-chapter - 1); body }

  context if target() == "html" {
    web(..args, pdf: pdf, url: url, repo: repo, chapters)
  } else {
    print(..args, running-head: running-head, chapters)
  }
}
