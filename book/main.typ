#import "template.typ": book

#show: book.with(
  title: "See You Later",
  version: "1",
  author: "Metaphor",
  subtitle: "Attack on Titan · The Final Arc",
  credit: [Based on _Attack on Titan_ by Hajime Isayama],
  running-head: "Tribute to AnR",
  first-chapter: 136,
  cover: (
    image: "assets/cover.jpg",
    layout: "full",  // "below" the title, or "full" page
    width: 100%,      // size of a "below" image
    opacity: 25%,    // lower fades into the page
    ink: none,        // title page text colour, e.g. white
  ),
  pdf: "see-you-later.pdf",
  url: "https://bymetaphor.github.io/see-you-later/",
  repo: "https://github.com/bymetaphor/see-you-later",
)

#include "chapters/136-nothing-stops.typ"
#include "chapters/137-the-neck.typ"
#include "chapters/138-guard.typ"
#include "chapters/139-i-didnt-lose.typ"
#include "chapters/140-the-scarf.typ"
#include "chapters/141-you-are-free.typ"
