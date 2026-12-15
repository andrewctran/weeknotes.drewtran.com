#import "@rookery/core:0.2.0": gutter, idea, ideate, slug
#import "@rheo/contents-panel:0.2.2": contents, stack

// The contents panel sits in the right rail, the same column as the margin
// notes, as on weeknotes.ohrg.org: rookery's `gutter` floats it right at the
// top of the note, and `sticky` keeps it in view while the notes scroll past.
#let rail = stack.with(wrap: gutter.with(sticky: true))

// One week, as `content/<name>.typ`:
//
//   #set document(title: "Week 51", date: datetime(year: 2026, month: 12, day: 20), keywords: ("dissertation", "chapel-hill"))
//   #show: weeknote.with(<26w51>)
//
//   == Intro
//   ...
//   == Dissertation
//   ...
//
// The week is one idea, `idea:26w51`, tagged `weeknote` plus the document's
// keywords: the threads that run through the week and where it was written.
// Each `==` section inside it becomes an idea of its own, named
// `26w51-<heading>` and shown with that permalink. It is also tagged with its
// heading (`== Dissertation` is tagged `dissertation`), undrawn, so a thread
// can be followed across weeks in search with `tags:dissertation`. Its date is the
// document's, the Sunday that ends the week, and the keywords double as the
// week's categories in the Atom feed.
#let weeknote(name, doc) = context {
  let week = str(name)
  let title = document.title
  let tags = ("weeknote",) + document.keywords

  // `.week-body` is the region the Atom feed carries: the week without the
  // site's header, footer and contents panel.
  // `.note-layout` is one block holding the rail and the note, so the rail can
  // float: `body` is a flex column (it keeps the footer at the bottom), and a
  // float does nothing as a flex item of its own.
  html.elem("div", attrs: (class: "note-layout"))[
    #show: contents.with(separator: idea, levels: (1,), stack: rail)
    #html.elem("div", attrs: (class: "week-body"), idea(
      name,
      title: title,
      tags: tags,
      display-tags: true,
      display-date: true,
      // No rule down the whole week: each section is bracketed instead.
      display-frame: false,
      ideate(
        doc,
        separator: heading.where(level: 2),
        title: (content, labels) => content,
        name: (content, labels) => week + "-" + slug(content),
        tags: (content, labels) => (slug(content),),
        // A section shows its permalink, `[idea:26w51-dissertation]`, as on
        // weeknotes.ohrg.org. Its tag is kept for search (`tags:dissertation`)
        // but not drawn: the week's own tags already list its threads.
        display-name: true,
        display-tags: false,
        // Each section is bracketed, as on weeknotes.ohrg.org: a tick at its
        // top-left corner and a rule down its left side.
        display-frame: true,
      ),
    ))
  ]
}
