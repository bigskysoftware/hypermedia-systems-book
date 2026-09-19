
#import "lib/definitions.typ": *
#import "lib/style.typ": *

#import "lib/definitions.typ": chapters
#import "lib/kdl.typ": parse-kdl-typeless, property, properties, value

#let html-document(path, content, ..args) = {
  document(
    path + "/index.html",
    ..args,
    {
      html.link(rel: "stylesheet", href: "/style.css")
      html.link(rel: "icon", href: "/favicon.png")
      content
    }
  )
}

// Division templates
#let render-division(node) = {
  let div-type = node.name
  let div-title = value(node, 0)
  let source = property(node, "compile")

  state("node-type").update(div-type)

  if node.name in ("LandingPage", "Frontmatter") {
    []

  } else if div-type in ("Copyright", "Dedication", "Foreword") {
    html-document(
      lower(div-type),
      title: text(div-type),
      include source
    )

  } else if div-type in ("Chapter",) {
    let chapter-counter = counter("chapter")
    context {
      let (chapter-no,) = chapter-counter.get()
      counter(heading).update((h1, ..) => (h1, chapter-no))
    }
    chapter-counter.step()
    html-document(
      source
        .replace(regex("ch\\d\\d-|-\\d-"), "")
        .replace(regex("\\.typ$"), ""),
      title: text(div-type),
      { set heading(offset: 1); include source }
    )
  } else if div-type in ("Introduction",) {
    html-document(
      "introduction",
      title: div-title,  
      { set heading(offset: 1); include source }
    )

  } else if div-type in ("TableOfContents",) {
    html-document(
      "book/contents",
      title: [Table of Contents],
    )[
      = Contents
      #outline(indent: 1em, depth: 4, title: none)
    ]

  } else if div-type in ("Index",) {
    
  } else if div-type in ("Part",) {
    html-document(
      property(node, "url"),
      title: div-title,
    )[
      = #div-title
      #outline(indent: 1em, depth: 4, title: none)
    ]

  } else {
    panic("Unrecognized node type: " + node.type)

  }

  for node in node.children { render-division(node) }
}

// Assemble book from outline
#let outline = parse-kdl-typeless(read("HypermediaSystems.kdl", encoding: "utf8"))
#let book = outline.at(0)

#let book-title = value(book, 0)
#let authors = properties(book, "author")

#for node in book.children { render-division(node) }

#asset("index.html", read("www/cover.html"))
#asset("cover.css", read("www/cover.css"))
#asset("style.css", read("www/style.css"))
#asset("color-customizer.js", read("www/color-customizer.js"))
#for image in (
  "favicon.png",
  "cover.png",
  "cover2.png",
) {
  asset("images/" + image, read("images/" + image, encoding: none))
}
#for font in (
  "Hypersystem.ttf",
  "Jaro_24pt-Regular.ttf",
  "Jaro_36pt-Regular.ttf",
  "Jaro_60pt-Regular.ttf",
  "Jaro_9pt-Regular.ttf",
  "Jaro-Regular.ttf",
  "LinBiolinum_Kah.ttf",
  "LinBiolinum_Rah.ttf",
  "LinBiolinum_RBah.ttf",
  "LinBiolinum_RIah.ttf",
  "LinLibertine_DRah.ttf",
  "LinLibertine_Mah.ttf",
  "LinLibertine_Rah.ttf",
  "LinLibertine_RBah.ttf",
  "LinLibertine_RBIah.ttf",
  "LinLibertine_RIah.ttf",
  "LinLibertine_RZah.ttf",
  "LinLibertine_RZIah.ttf",
) {
  asset("fonts/" + font, read("fonts/" + font, encoding: none))
}
