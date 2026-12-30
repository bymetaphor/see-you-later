// "Chapters 136–141", counted from the headings.
#let chapter-range(first) = context [Chapters #first–#(first + query(heading).len() - 1)]

// web
#let web(title: "", version: "", author: "", subtitle: "", range: [], credit: [], pdf: "", repo: "", body) = {
  let el(tag, body, ..attrs) = html.elem(tag, attrs: attrs.named(), body)

  show heading.where(level: 1): it => el("h2", {
    el("small", [Chapter #counter(heading).display()])
    it.body
  })

  el("style", read("style.css"))
  el("header", {
    el("h1", title)
    el("p", subtitle)
    el("p", range)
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
}

// pdf
#let print(title: "", version: "", author: "", subtitle: "", range: [], credit: [], running-head: "", body) = {
  let caps(body) = text(size: 9pt, tracking: 0.14em, upper(body))

  set text(font: "Libertinus Serif", size: 11pt)
  set par(justify: true, leading: 0.68em, spacing: 0.68em,
    first-line-indent: (amount: 1.4em, all: false))
  set page(width: 5.5in, height: 8.5in,
    margin: (inside: 0.8in, outside: 0.65in, top: 0.85in, bottom: 0.8in))

  // Title page
  align(center, {
    v(1.6in)
    text(size: 30pt, title)
    v(0.5em)
    line(length: 1.2in, stroke: 0.5pt)
    v(0.5em)
    caps(subtitle)
    v(0.2em)
    caps(range)
    v(1fr)
    caps(author)
    v(0.6em)
    text(size: 9pt, style: "italic", credit)
    v(0.2em)
    text(size: 9pt, [Version #version])
  })
  pagebreak()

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
  running-head: "", first-chapter: 1, pdf: "", repo: "", body,
) = {
  set document(title: title, author: author)
  set text(lang: "en", region: "US")
  set heading(numbering: "1")

  let args = (title: title, version: version, author: author, subtitle: subtitle,
    range: chapter-range(first-chapter), credit: credit)
  let chapters = { counter(heading).update(first-chapter - 1); body }

  context if target() == "html" {
    web(..args, pdf: pdf, repo: repo, chapters)
  } else {
    print(..args, running-head: running-head, chapters)
  }
}
