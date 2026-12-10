# Palaeoverse Modules

Directory of teaching modules built by the Palaeoverse team.

# Requirements

Building modules requires Quarto >= 1.10.18 and Pandoc >= 3.10.0. See [this page](https://quarto.org/docs/get-started/) to install Quarto. You can check the Quarto and Pandoc versions by running `quarto check` in the terminal. Rendering also runs two small R scripts first (see [Multi-page modules and sidebars](#multi-page-modules-and-sidebars)), which need the `yaml` R package.

# Building a module

Every module should contain Quarto (.qmd) content that renders a long-form website page (for async learning) plus a reveal.js slide deck (for live teaching). There are many ways to accomplish this; we've outlined and templated the three strategies that we think work well below. Pick one of them and start from its template in
[`_templates`](_templates):

  |     | Strategy                                                                                                                                                                                                                                                     | Start from                                                                                                                  |
  | --- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
  | 1   | **One file, slide layout by filter.** A single `index.qmd` registers the [`web_and_slides.lua`](web_and_slides.lua) filter, which turns your prose into speaker notes and breaks the remaining content into slides for you (ideal if you are new to Quarto). | [`template_single_file.qmd`](_templates/template_single_file.qmd)                                                           |
  | 2   | **One file, interleaved by hand.** A single `index.qmd` using plain Quarto conditional content (ideal if you are comfortable with Quarto syntax and don't have too many customizations).                                                                     | [`template_single_file_interleaved.qmd`](_templates/template_single_file_interleaved.qmd)                                   |
  | 3   | **Two separate files.** A long-form document and a slide deck, maintained side by side (ideal if you really need customized content for both formats).                                                                                                       | [`template_long_format.qmd`](_templates/template_long_format.qmd) + [`template_slides.qmd`](_templates/template_slides.qmd) |

Strategies 1 and 2 render one file to both formats, so Quarto links the page and
the deck for you under "Other Formats". Strategy 3 renders two independent
documents, so the long-form file has to point at the deck itself with an
`other-links:` entry (see the template for an example).

**Note that, no matter which template you choose, you need to copy the `_templates/style` subfolder in your module folder, since it is used to style the slides.**

Any of the three can also carry editable, runnable code cells; see
[Interactive code cells](#interactive-code-cells) below.

## 1. One file, slide layout by the Lua filter

*Best when the page and the deck say the same things in the same order.*

Write `index.qmd` once, marking prose with `.narration` and the occasional
divergence with `.slides-only` / `.html-only`; the filter does the rest (see
[Authoring a module](#authoring-a-module) below for the classes and the slide
layout it applies). You can get there two ways:

- **Tag as you go.** Copy [`template_single_file.qmd`](_templates/template_single_file.qmd)
  and write with the blocks from the start.

- **Write long-form first, then convert.** Draft the module as an ordinary
  written tutorial (see [`template_single_file_draft.qmd`](_templates/template_single_file_draft.qmd) for an example)
  and run `web_and_slides.r` over it once:

  ```sh
  Rscript web_and_slides.r mymodule/index.qmd.orig mymodule/index.qmd
  quarto render mymodule/index.qmd
  ```

  Then clean up by hand: act on any headings the script flagged, and add
  `.slides-only` / `.html-only` blocks where the outputs should diverge.

The script is meant as a **single pass once the long-form version is finished**,
though in principle it can be run repeatedly. Once
you start hand-editing the converted file, keep editing that file. If you would
rather keep iterating on the prose, keep it alongside as `index.qmd.orig` and
regenerate.

Once the filter is registered and copied into the module directory, you get the
following automatic behavior:

- slides close after each figure
- deeper headings become their own slides
- callouts keep their boxes (and collapsed callouts stay collapsed)
- content on long slides is shrunk as needed
- back-to-back code chunks are revealed one at a time

## 2. One file, interleaved by hand

*Best when you want the slides laid out exactly as you wrote it, with no filter in
the way.*

Same single-file idea, but using Quarto's own conditional content instead of our
classes, so there is nothing to generate and nothing to register:

  | Class                                           | Behavior                                                                      |
  | ----------------------------------------------- | ----------------------------------------------------------------------------- |
  | `::: {.notes}`                                  | Quarto renders it as prose on the page and as speaker notes in the slide deck |
  | `::: {.content-visible when-format="revealjs"}` | Content is only rendered on the slides, not on the page                       |
  | `::: {.content-hidden when-format="revealjs"}`  | Content is only rendered on the page, not on the slides                       |

In exchange for the control you take on the work the
filter was doing: slides do not close after a figure, deeper headings do not
become their own slides, callouts keep their boxes, and long slides need
`{.smaller}` or `{.scrollable}`. You can reveal your own content with `. . .`,
`::: {.fragment}` or `::: {.incremental}`.

## 3. Two separate files

*Best when the tutorial and the talk genuinely differ (e.g., different order,
different examples, different depth).*

Keep a long-form `index.qmd` and a separate slide deck whose `output-file:` is
`index-slides.html`, and maintain them independently. Nothing links them
automatically, so the long-form file needs the `other-links:` entry shown in
[`template_long_format.qmd`](_templates/template_long_format.qmd). Anything the
two share has to be kept in sync by hand.

## Interactive code cells

*Optional, and works with any of the three strategies above.*

Cells can be made editable and runnable in the reader's browser with the [quarto-live](https://r-wasm.github.io/quarto-live/)
extension. [`template_single_file_live.qmd`](_templates/template_single_file_live.qmd)
showcases strategy 1 with interactive cells, an exercise, and a hidden solution.

Four things change:

1. **Install the extension into the module directory and commit it** with
   `cd mymodule && quarto add r-wasm/quarto-live`.
2. **The formats become `live-html` and `live-revealjs`.** They derive from the
   usual formats, so `.narration`, the conditional-content classes and the whole
   slide layout keep working.
3. **`engine: knitr`, plus `{{< include _extensions/r-wasm/live/_knitr.qmd >}}`
   near the top.** That include registers the passthrough engines knitr needs to
   leave `{webr}` blocks alone.
4. **Interactive cells are `{webr}` instead of `{r}`.** A `{r}` chunk still runs
   at render time, so use it for figures baked into the page and `{webr}` for
   code the reader should type in.

Note that interactive cells are
deliberately left out of the code build-up, so two editors under one heading
share a slide rather than appearing one after the other.

The cost is borne by the reader: the first run downloads a WebAssembly R build,
and any package a cell uses is fetched at run time. This is worth keeping in mind
for live teaching on unreliable wifi.

### A separate webR version of a page

*Optional, for pages that should stay static (no downloads, works offline) but
also offer an interactive copy, e.g., for workshop attendees without R installed.*

A page can render to both its normal `html` page and a `live-html` copy at its
own URL, each linking to the other.
[`palaeoverse/phanerozoic-reefs.qmd`](palaeoverse/phanerozoic-reefs.qmd) is a
working example, with its helpers in [`palaeoverse/_webr`](palaeoverse/_webr).

1. **Install quarto-live** in the module as above, and copy `_webr/mirror.R` and
   `_webr/mirror.lua` into the module.

2. **Add the second format** alongside `html`, with `webr-version: true` as the
   flag that tells the two apart, and register the filter:

   ```yaml
   engine: knitr
   format:
     html:
       other-links:
         - text: Interactive version (webR)
           href: mypage-webr.html
     live-html:
       output-file: mypage-webr.html
       webr-version: true
       other-links:
         - text: Static version
           href: mypage.html
   webr:
     cell-options:
       autorun: true
   filters:
     - at: pre-ast
       path: _webr/mirror.lua
   ```

3. **Include `_knitr.qmd`** near the top, and call `source("_webr/mirror.R")` in
   an `include: false` setup chunk.

Every visible `{r}` chunk is then copied into an interactive cell in the webR
version, so the reader's browser session follows the page:

  | Chunk                  | Static version | webR version                     |
  | ---------------------- | -------------- | -------------------------------- |
  | evaluated              | unchanged      | cell that runs on page load      |
  | `eval: false`          | unchanged      | cell that runs only when clicked |
  | `include: false`       | unchanged      | unchanged (runs at render only)  |
  | `webr.mirror: false`   | unchanged      | unchanged (static code/output)   |

Content for only one version goes in
`::: {.content-visible when-meta="webr-version"}` or
`::: {.content-visible unless-meta="webr-version"}` (e.g., a scratchpad
`{webr}` cell in an exercise). Install packages from a hidden cell in such a
div rather than with `webr.packages`. Downloaded files such as `.rds` data have
to be listed under the format's `resources:` to reach the browser.

Both formats share one `freeze` entry, which is why the copies are made by
knitr for both and only sorted out by the Lua filter. Don't use per-format
`knitr:` options for this, since the frozen results of one format would
overwrite the other's.

Packages that need system calls, V8 or downloads may not work in webR. For
**palaeoverse**, `_webr/setup.R` loads a stub of `h3jsr` (its V8 dependency
crashes webR), so code that relies on `h3jsr` (`bin_space()`, part of
`tax_range_space()` and the `"grid"` method of `palaeorotate()`) fails.
`palaeorotate()` also can't download from the browser, so the example page
loads palaeocoordinates saved at render time.

## Multi-page modules and sidebars

*Optional, for modules with more than one web page (e.g., a main page plus
separate exercise pages).*

A module with several pages can have a sidebar on the left listing them. To add
one, put a `_sidebar.yml` in the module folder that lists the pages in the order
they should appear. Paths are relative to the module folder:

```yaml
# mymodule/_sidebar.yml
- index.qmd
- exercise1.qmd
- exercise2.qmd
- text: Slides                # optional: a link to the slide deck
  href: index-slides.html
- section: "Appendix: extra material"
  href: appendix/index.qmd    # the section title links to this page
  contents:
    - appendix/exercise1.qmd
```

Each entry can be:

- **a page**, given by its `.qmd` path; the sidebar shows the page's `title`
- **a link with your own label**, as `text:` and `href:`. The `href` can point
  at a page, at rendered output such as `index-slides.html`, or at an external
  URL.
- **a section**, as `section:` (its title), an optional `href:`, and a
  `contents:` list of more entries

For modules with a `_sidebar.yml`, every page listed in `_sidebar.yml` gets the sidebar, and pages that are not listed do not get the sidebar. Each page must be listed explicitly by name; the `auto` and `contents: auto` options are not supported.
If a `_sidebar.yml` is not present in a module, the module will not get sidebar, even if it has multiple pages.

# Authoring a module with the Lua filter

This section covers **strategy 1** in detail: the front matter is much the same
whichever strategy you pick, but the classes and the automation below come from
the two files at the root of this repo.

  | File                 | Role                                                                                                                                             |
  | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
  | `web_and_slides.lua` | Pandoc/Quarto filter, applied at render time. Decides what appears on the website, what appears on the slides, and how the slides are broken up. |
  | `web_and_slides.r`   | One-shot authoring helper. Converts a finished long-form document into the tagged form the filter expects.                                       |

## Front matter

Start from an existing module (`ggplot/index.qmd` is a good template). These
fields matter:

```yaml
---
title: "Plotting in R with ggplot2"
description: "Visualizing your data with the grammar of graphics"
author: "Will Gearty"
categories: [r, tidyverse, data-visualisation]   # various tags
difficulty: Beginner                  # Beginner/Intermediate/Advanced
image: images/2d_density.png          # thumbnail for module
format:
  html: default
  revealjs:
    smaller: true
    output-file: index-slides.html    # the deck, alongside the page
execute:
  output-location: fragment           # slide output reveals on click
  echo: true
  freeze: auto                        # must be auto, not true
filters:
  - at: pre-ast
    path: web_and_slides_autogenerated.lua
---
```

`difficulty`, `categories` and `freeze: auto` are enforced by CI (see
[Technical summary](#technical-summary)). The `filters` entry is what activates
everything below; `web_and_slides.r` adds it for you, or you can copy it.

Don't set `date:`: the website adds it when it syncs the modules, using the
date of the last commit that changed the file.

## Writing for two outputs

Three fenced-div (`:::`) classes control where content lands:

  | Class          | Website Tutorial | Slides             |
  | -------------- | ---------------- | ------------------ |
  | `.narration`   | normal prose     | speaker notes      |
  | `.slides-only` | dropped          | shown on the slide |
  | `.html-only`   | shown            | dropped            |

Anything not wrapped in one of these appears in both outputs. So the usual shape
of a module is: headings and code chunks shared by both outputs, the connecting
prose in `.narration` (a paragraph on the page, a note you talk from on the
slide), and the occasional `.slides-only` bullet summary or `.html-only` aside.

````markdown
## Making a scatter plot

::: {.narration}
On the website this is a paragraph of explanation. On the slides it is what you
say out loud while the plot is up.

Consecutive paragraphs can share one block.
:::

::: {.slides-only}
-   x is body mass
-   y is flipper length
:::

```{r}
ggplot(penguins) +
  aes(x = body_mass, y = flipper_len) +
  geom_point()
```
````

## Automated slide rendering via `web_and_slides.lua`

The following changes are applied to the reveal.js slides via our custom Lua filter:

- **Headings become slides:** `##` starts a slide as usual; `###` and deeper are
  promoted so each also gets its own slide, instead of piling onto the parent.
  A `#` heading becomes a centered divider slide, so don't put content under one.
- **One plot per slide:** The slide closes after each figure. Prose that follows
  a figure moves to the next slide (introducing it), unless nothing but prose
  remains before the next heading — then it stays put rather than making a blank
  slide. Split slides repeat the current heading, so they keep a title.
- **Callouts get their own slide:** A callout is un-boxed onto a slide of its
  own, titled by its own heading. Give a callout a `## Heading` as its first line
  (rather than `title="..."`) if you want that title on the slide; an untitled
  callout keeps the section title.
- **Collapsed callouts stay hidden:** A callout with `collapse="true"` keeps its
  box and title instead of being un-boxed, and its body is held back as a
  reveal.js fragment, so a solution is revealed on the next advance rather than
  given away. This applies wherever the callout sits, including inside a broader
  callout. (reveal.js ignores Quarto's own `collapse`, hence the fragment.)
- **Multi-chunk slides build up:** A slide holding two or more code chunks is
  expanded into an auto-animate sequence: one step per chunk, earlier chunks
  staying on screen, and the notes for each chunk advancing with it.

Preview both outputs with:

```sh
quarto render ggplot/index.qmd     # -> index.html and index-slides.html
```

## `web_and_slides.r` Helper

The `web_and_slides.r` helper file takes a long-form document and mechanically prepares it:

```sh
Rscript web_and_slides.r <input.qmd> [output.qmd]
    [--filter=<path/to/filter.lua>] [--no-inject] [--no-settings]
```

It does the following:

1. Wraps each set of consecutive prose paragraphs in a single
   `::: {.narration}` block. Headings, code chunks, lists, blockquotes,
   tables, standalone images, and existing fenced divs (including callouts and
   everything inside them) are left untouched.
2. Registers the filter in the front matter at the `pre-ast` stage, replacing any
   earlier registration. `--no-inject` skips this; `--filter=` names a different
   file.
3. Sets slide-friendly YAML (skip with `--no-settings`):
   - adds `execute.echo: true` (renders source code on slides)
   - adds `execute.output-location: fragment` (renders code results as separate chunk)
   - adds `format.revealjs.smaller: true` (text shrinks to fit on slides)
   - removes `format.revealjs.scrollable` (disables scrolling through slides)
4. Reports headings that will render awkwardly (e.g., `#` become centered title slides).
   You should fix these by hand.

The front matter is checked for valid YAML before anything is written. Needs the
`readr`, `stringr`, `yaml`, and `fs` packages.

With no `output.qmd` specified it rewrites the input in place.

# Additional references:

- Quarto tutorial ([with Positron](https://quarto.org/docs/get-started/hello/positron.html) | [with RStudio](https://quarto.org/docs/get-started/computations/rstudio.html))
- [Markdown basics in Quarto](https://quarto.org/docs/authoring/markdown-basics.html)
- [HTML basics in Quarto](https://quarto.org/docs/output-formats/html-basics.html)
- [Revealjs in Quarto](https://quarto.org/docs/presentations/revealjs/)
- [Quarto Listings](https://quarto.org/docs/websites/website-listings.html)
