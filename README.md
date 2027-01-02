# See You Later

An alternative ending to *Attack on Titan* by Hajime Isayama, chapters 136–141.

**[Read online](https://bymetaphor.github.io/see-you-later/)** · [Past versions](../../releases)

## Contribute

Open a chapter in [`book/chapters`](book/chapters), click the pencil, make your change and open a pull request. Once merged, the website and PDF update themselves.

Chapters are plain text in [Typst](https://typst.app/docs):

```typst
= Chapter Title

Leave an empty line between paragraphs.

"Straight quotes are fine," she said. _This is italic._
```

Stick to text and italics; layout commands don't work on the website. New chapters also need an `#include` line in [`book/main.typ`](book/main.typ).

**Cover:** set `cover` in [`book/main.typ`](book/main.typ). Images live in [`book/assets`](book/assets). PNG and JPEG work; convert others first (`ffmpeg -i in.webp -q:v 2 book/assets/cover.jpg`). Link previews show the PDF title page, rendered by the workflows with [`book/card.typ`](book/card.typ).

```typst
cover: "assets/cover.png",     // small image below the title

cover: (
  image: "assets/cover.jpg",
  layout: "full",              // "full" page, or "below" the title
  opacity: 20%,                // lower fades into the page
  width: 100%,                 // size of a "below" image
  ink: none,                   // title page text colour, e.g. white
),
```

**Preview:** download `preview` from your pull request's Check run, or run this with Typst 0.15.1:

```sh
typst watch --features html --format html book/main.typ
```

**Release (maintainer):** change `version` in `book/main.typ` and merge.
