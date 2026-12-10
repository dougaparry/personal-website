# Runs after `quarto render` and edits only the copies in _site/:
#   1. adds a canonical link to every page (including the pre-built ESM Primer)
#   2. adds the ESM Primer to the sitemap, which Quarto leaves out
#   3. gives the Primer's front page a description
#   4. makes social previews use each page's own description
#   5. adds the GoatCounter snippet to the Primer, which _quarto.yml cannot reach

site <- "https://dougaparry.com/"
out  <- "_site"

read_utf8  <- function(f) readLines(f, warn = FALSE, encoding = "UTF-8")
write_utf8 <- function(x, f) writeLines(x, f, useBytes = TRUE)
page_url   <- function(p) paste0(site, sub("index\\.html$", "", p, useBytes = TRUE))

add_to_head <- function(p, tag) {
  f <- file.path(out, p)
  x <- read_utf8(f)
  i <- grep("</head>", x, fixed = TRUE, useBytes = TRUE)[1]
  if (is.na(i)) return(invisible())
  write_utf8(append(x, tag, after = i - 1), f)
}

has <- function(p, pattern)
  any(grepl(pattern, read_utf8(file.path(out, p)), fixed = TRUE, useBytes = TRUE))

primer <- file.path("esm-primer", list.files(file.path(out, "esm-primer"), "\\.html$"))
research <- file.path("research", list.files(file.path(out, "research"), "\\.html$"))
pages  <- c(list.files(out, "\\.html$"), research, primer)

# Keep in step with the snippet under include-in-header in _quarto.yml.
counter <- paste0('<script data-goatcounter="https://dougaparry.goatcounter.com/count" ',
                  'async src="https://gc.zgo.at/count.js"></script>')
for (p in primer) {
  if (!has(p, "data-goatcounter")) add_to_head(p, counter)
}

for (p in pages) {
  if (!has(p, 'rel="canonical"'))
    add_to_head(p, sprintf('<link rel="canonical" href="%s">', page_url(p)))
}

front <- "esm-primer/index.html"
if (front %in% pages && !has(front, 'name="description"')) {
  add_to_head(front, paste0(
    '<meta name="description" content="A brief primer on experience sampling (ESM), ',
    'ecological momentary assessment and related intensive longitudinal methods, ',
    'from study design to data analysis, by Douglas A. Parry.">'))
}

for (p in pages) {
  f <- file.path(out, p)
  x <- read_utf8(f)
  d <- grep('<meta name="description"', x, fixed = TRUE, useBytes = TRUE, value = TRUE)
  if (!length(d)) next
  d <- sub('.*<meta name="description" content="([^"]*)".*', "\\1", d[1], useBytes = TRUE)
  for (key in c('property="og:description"', 'name="twitter:description"')) {
    i <- grep(key, x, fixed = TRUE, useBytes = TRUE)
    x[i] <- sprintf('<meta %s content="%s">', key, d)
  }
  write_utf8(x, f)
}

# A year-only "issued" date comes out of Quarto as 1 January; keep just the year.
for (p in research) {
  f <- file.path(out, p)
  x <- read_utf8(f)
  x <- sub('(name="citation_[a-z_]*date" content="[0-9]{4})-01-01"', '\\1"', x, useBytes = TRUE)
  write_utf8(x, f)
}

sitemap <- file.path(out, "sitemap.xml")
if (file.exists(sitemap)) {
  x <- read_utf8(sitemap)
  x <- sub(paste0(site, "index.html<"), paste0(site, "<"), x, fixed = TRUE)
  new <- vapply(primer, page_url, character(1))
  new <- new[!vapply(new, function(u) any(grepl(paste0(">", u, "<"), x, fixed = TRUE)), logical(1))]
  i <- grep("</urlset>", x, fixed = TRUE)[1]
  if (length(new) && !is.na(i))
    x <- append(x, sprintf("  <url>\n    <loc>%s</loc>\n  </url>", new), after = i - 1)
  write_utf8(x, sitemap)
}
