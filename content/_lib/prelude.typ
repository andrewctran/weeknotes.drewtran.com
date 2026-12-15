// Spliced into every page by `[spine] prelude`, so the imports have to be
// root-absolute: a relative path would resolve against each page's directory.
#import "/content/_lib/template.typ": template
#import "/content/_lib/components.typ": entity, notice, page-columns, side-box
#import "/content/_lib/weeknote.typ": weeknote
#import "@rookery/core:0.2.0": footnote, idea, window

#show: template
