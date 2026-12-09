# Douglas A. Parry

Source for my academic website, **[dougaparry.com](https://dougaparry.com)**.

I am an Assistant Professor of Media Psychology at the Vrije Universiteit
Amsterdam. I study how adolescents and young adults engage with digital media,
what this means for cognition and well-being, and how to measure that use well.

## On the site

- [About](https://dougaparry.com): research interests and affiliations
- [Publications](https://dougaparry.com/publications.html): articles, chapters and conference papers
- [Brief Experience Sampling Primer](https://dougaparry.com/esm-primer/): an introduction to ESM, EMA and related intensive longitudinal methods

## How it is built

The site is written in [Quarto](https://quarto.org). Every push to `main` runs a
GitHub Actions workflow that renders the site and deploys it to Netlify.

| Path | Contents |
|---|---|
| `index.qmd` | Home page |
| `publications.qmd`, `publications.bib` | Publication list, generated from BibTeX with base R |
| `esm-primer/` | Pre-built Quarto book, copied across without re-rendering |
| `_quarto.yml`, `styles.scss` | Navigation, metadata and styling |
| `scripts/post-render.R` | Canonical links, sitemap entries and analytics for the Primer |
| `files/` | CV and paper PDFs |
| `blog.qmd`, `posts/` | Blog, currently switched off |

## Working on it

Building locally needs [Quarto](https://quarto.org/docs/get-started/), R and the
`rmarkdown` package.

```bash
quarto preview
```

**Publications.** Export the "My Publications" collection from Zotero as BibTeX,
replace `publications.bib` (leaving out the `file` and `abstract` fields), and
push. A PDF saved as `files/papers/<citation key>.pdf` is linked automatically.

**Blog.** To switch it back on, follow the comment under `render:` in
`_quarto.yml` and add the Blog link to the navbar.

## Analytics

Page views are counted with [GoatCounter](https://www.goatcounter.com), which
does not use cookies.
