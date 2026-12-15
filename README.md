# weeknotes.drewtran.com

Andrew Tran's weekly research journal, published at [weeknotes.drewtran.com](https://weeknotes.drewtran.com). It is modeled on Lachlan Kermode's [weeknotes.ohrg.org](https://weeknotes.ohrg.org) and styled like [drewtran.com](https://drewtran.com).

The site is written in [Typst](https://typst.app) and compiled by [Rheo](https://rheo.ohrg.org), a static site engine. [Rookery](https://rookery.ohrg.org) turns each week, and each section of a week, into a linkable, tagged note. GitHub Actions builds the site and deploys it to GitHub Pages on every push to `main`.

## Quick start

You need `bash`, `curl`, `unzip` and `python3` on macOS or Linux, plus [`just`](https://github.com/casey/just). `bin/rheo` downloads the Rheo version pinned in `rheo.toml` into `.rheo-binary/` the first time it runs.

```sh
just dev
```

This serves the site at http://localhost:3000 and reloads it whenever you save.

| Command | What it does |
| --- | --- |
| `just dev` | Serves the site at http://localhost:3000 with live reload. |
| `just new-week` | Creates this week's file, for example `content/26w51.typ`. |
| `just build` | Builds the deployable site into `build/html`, the same way CI does. |
| `just clean` | Deletes `build/`. |

## Writing a week

Run `just new-week`. It creates `content/<YY>w<WW>.typ` for the current ISO week, dated the Sunday that ends it, and refuses to overwrite a week that already exists:

```typst
#set document(
  title: "Week 51",
  date: datetime(year: 2026, month: 12, day: 20),
  keywords: ("dissertation", "chapel-hill"),
)
#show: weeknote.with(<26w51>)

== Intro

...

== Dissertation

...
```

- **`keywords`** are the week's tags: the threads that run through it and where it was written. The homepage turns every tag into a filter pill, and the Atom feed uses them as categories.
- **Every `==` section becomes its own note**, published at `/ideas/26w51-dissertation.html` and shown on the week with its permalink, `[idea:26w51-dissertation]`, as on weeknotes.ohrg.org. Each section is also tagged with its heading (`dissertation`) without the tag being drawn, so a thread can be followed across weeks with search, for example `tags:dissertation`. Rename a heading and its note's URL changes with it.
- **The week itself** is the note `idea:26w51`, published at `/ideas/26w51.html` (which the homepage links to) and at `/26w51.html` (which the feed links to). Both pages carry a contents panel listing the sections.
- **Link to another note** with `@idea:26w50-dissertation`.
- **Footnotes and citations go in the margin**, beside the line that carries their marker, as on weeknotes.ohrg.org. Write a footnote with `#footnote[...]`. Cite with `@key` or `@key[p.~12]`, where the key is an entry in `content/references.bib` (export it from Zotero, or write BibTeX by hand). Each citation becomes a margin note holding the full reference in Chicago notes style, so no References block is printed. On screens narrower than 769px the notes move to a block under their section. `references.bib` starts empty, and no bibliography is loaded until it has an entry, because Typst refuses an empty one.

A week is published when it is pushed. Keep a draft out of the build by leaving it uncommitted, or outside `content/`.

## Project layout

```
content/
  index.typ            homepage: the list of weeks, the About boxes and the feed
  references.bib       the BibTeX entries `@key` citations draw from
  <YY>w<WW>.typ        one file per week
  _lib/
    prelude.typ        spliced into the top of every page
    template.typ       header, footer, Subscribe, search and the Rookery theme
    weeknote.typ       `weeknote`: turns a week's file into notes
    components.typ     page-columns, notice, side-box, entity (shared with drewtran.com)
style.css              every style on the site
rheo.toml              Rheo version, content directory and package sources
bin/rheo               runs the pinned Rheo, downloading it on first use
bin/new-week           `just new-week`
build.sh               the production build used by CI and `just build`
CNAME                  the custom domain, copied into the build for GitHub Pages
```

## Before the first week

With no weeks, the homepage shows a "No weeks yet" notice, and the header's Subscribe is a plain email link. Rookery writes no search index and `@rheo/feeds` writes no `feed.xml` for an empty site, so search and the Atom feed appear in the header with the first week.

## Packages

Every package is downloaded from GitHub, never from releases.ohrg.org, where the newer versions are published. `rheo.toml` pins them:

| Package | Version | Source |
| --- | --- | --- |
| Rheo | 0.6.4 | GitHub releases of `freecomputinglab/rheo` (`bin/rheo`) |
| `@rookery/core`, `@rookery/search` | 0.2.0 | the `freecomputinglab/rookery` git tree, pinned to a commit |
| `@rheo/feeds`, `@rheo/contents-panel` | 0.1.1, 0.2.2 | GitHub releases of `freecomputinglab/rheo-packages` |

Rheo's built-in source for `@rheo` packages is not GitHub, which is why `rheo.toml` sets `[packages.rheo]`. To upgrade, change `version`, `rev` or the version in an `@...:x.y.z` import, and check each package's `min_version` in its `typst.toml` against the Rheo version. CI's cache key is a hash of `rheo.toml`.

## Deployment

`.github/workflows/deploy.yml` runs `bash build.sh` and publishes `build/html` to GitHub Pages on every push to `main`. It can also be started from the Actions tab. The repository's Pages source must stay set to "GitHub Actions".

DNS for `drewtran.com` is on Cloudflare: `weeknotes` is a `CNAME` to `andrewctran.github.io`, set to DNS only (grey cloud) so GitHub can issue the HTTPS certificate.

### Moving to Cloudflare Pages, if the source should be private

The repository is public because GitHub's free plan serves Pages only from public repositories. **Recommendation:** stay on GitHub Pages while the source has nothing private in it, so all four of Andrew's sites deploy the same way. Move to Cloudflare Pages only if the source needs to be private, for example to keep drafts in the repository or to use a licensed font. Cloudflare Pages is free from a private repository, the DNS is already on Cloudflare, and Lachlan's sites are hosted there.

To move:

1. In the Cloudflare dashboard, go to Workers & Pages, then Create, then Pages, then Connect to Git, and choose `andrewctran/weeknotes.drewtran.com` with production branch `main`.
2. Set the build command to `bash build.sh` and the output directory to `build/html`. Leave the framework preset as None. Rheo 0.6.4's Linux binary is downloaded by `bin/rheo`, so nothing else needs installing. Python is needed only by `just new-week`, not by the build.
3. Under the project's Custom domains, add `weeknotes.drewtran.com`. Cloudflare rewrites the `weeknotes` DNS record to point at the Pages project.
4. Once the Cloudflare deployment serves correctly, delete `.github/workflows/deploy.yml` and `CNAME`, drop the `cp CNAME` line from `build.sh`, turn off Pages in the GitHub repository's settings, and make the repository private.

`build.sh` deletes `build/html` before compiling, so Cloudflare's build cache can't leave stale pages behind.
