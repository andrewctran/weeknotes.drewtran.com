#set document(title: "Weeknotes")

#import "@rookery/core:0.2.0": ideas, window
#import "@rheo/feeds:0.1.1": configure, feed, spine

// A week's page is named for its ISO week, `26w51`.
#let WEEK = regex("^[0-9]{2}w[0-9]{2}$")

// One Atom entry per week, carrying the week's whole page. Its title, date
// and categories come from the `#set document(..)` line each week opens on.
#configure(feeds: (
  feed(
    title: "Andrew Tran: Weeknotes",
    base-url: "https://weeknotes.drewtran.com",
    author: "Andrew Tran",
    sources: (spine(filter: e => e.handle.match(WEEK) != none, select: ".week-body"),),
  ),
))

#let email = link("mailto:hi@drewtran.com")[hi\@drewtran.com]

#page-columns(
  context {
    let weeks = ideas(tagged: "weeknote", body: false)
    if weeks.len() == 0 {
      notice("No weeks yet.")[
        The first week will be listed here, newest first.

        To hear when it's up, email #email.
      ]
    } else {
      // A pill for every thread and place the weeks are tagged with.
      let threads = weeks.map(w => w.tags).flatten().dedup().filter(t => t != "weeknote").sorted()
      window(
        tagged: "weeknote",
        sort: "date",
        unfurl: 0,
        backlink: false,
        display-date: true,
        display-tags: true,
        display-filter: true,
        display-filter-tags: threads,
      )
    }
  },
  [
    #side-box("What is this?")[
      My weekly research journal: what I read, wrote and built each week.
      Filter the weeks by the threads that run through them, or by where they were written.
      For essays and longer pieces, see #link("https://drewtran.com")[my main site].
    ]
    #side-box("About the author")[
      I'm Andrew Tran, a Ph.D. candidate in Comparative Literature at the #link("https://www.unc.edu")[University of North Carolina].
      Most of my research originates, in some capacity, from directing the #link("https://machinelearninghumanities.org")[Machine Learning Humanities] collaborative.

      #email
    ]
  ],
)
