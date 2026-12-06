# Academic Website — Manzur H. Maswood

Personal academic website for research, publications, teaching, and curriculum vitae.

**Live website:** <https://www.maswood.study/>  
**Repository:** <https://github.com/mmaswood/mmaswood.github.io>  
**Platform:** Quarto, GitHub Pages, and Cloudflare  
**Maintenance workflow:** RStudio and GitHub Desktop

## 1. Website architecture

The website is developed locally in RStudio using Quarto. Quarto converts the `.qmd` source files into static HTML in the `docs/` directory and generates the downloadable CV as a PDF using Typst. Both source and rendered files are version-controlled in GitHub. GitHub Pages publishes the rendered files from the `main` branch, `/docs` folder. No separate web server or continuously running application is required.

Cloudflare manages DNS and the root-domain redirect. The `www` subdomain points directly to GitHub Pages. The website remains online when RStudio, GitHub Desktop, and the local computer are closed.

The current workflow deliberately uses local rendering rather than a custom GitHub Actions rendering workflow. GitHub Pages handles deployment after the rendered files are pushed.

## 2. Project structure

The following is the expected structure based on the current configuration. Some generated files and directories are omitted for clarity.

```text
mmaswood.github.io/
├── README.md                  # This maintenance guide
├── _quarto.yml                # Site-wide configuration
├── index.qmd                  # Home / academic profile and contact information
├── research.qmd               # Research agenda and projects
├── publications.qmd           # Publications
├── teaching.qmd               # Teaching
├── cv.qmd                     # CV content, PDF preview, and download buttons
├── 404.qmd                    # Custom page-not-found page
├── styles.css                 # Custom design and accessibility rules
├── theme.scss                 # Cosmo theme overrides and system fonts
├── CNAME                      # Source copy of custom domain
├── structured-data.html       # Homepage canonical, preload, and JSON-LD
├── analytics.html             # Cloudflare Web Analytics snippet
├── accessibility.html         # Quarto navigation ARIA workaround
├── images/
│   ├── portrait.jpg           # Optimized live portrait
│   ├── portrait.png           # Original portrait, if retained locally
│   └── favicon.png            # Browser icon
├── files/
│   ├── Manzur_Maswood_CV.qmd   # PDF layout and typography
│   ├── _cv-print.lua           # Converts CV Markdown into the print layout
│   └── _fonts/                # Bundled TeX Gyre Pagella fonts and license
└── docs/                      # Generated website; published by GitHub Pages
    ├── CNAME
    ├── .nojekyll
    ├── index.html
    ├── research.html
    ├── publications.html
    ├── teaching.html
    ├── cv.html
    ├── 404.html
    ├── robots.txt
    ├── sitemap.xml
    ├── images/
    ├── files/
    │   └── Manzur_Maswood_CV.pdf  # Generated downloadable CV
    └── site_libs/
```

**Edit source files in the project root, not generated files inside `docs/`.** A future render can overwrite generated files. Keep the `docs/` directory tracked in Git because it is the publishing source for this setup.

## 3. Regular website updates

### Before editing

1. Open GitHub Desktop and select `mmaswood.github.io` on the `main` branch.
2. Click **Fetch origin**. If GitHub Desktop offers **Pull origin**, pull any remote updates before editing. If there are local changes or a merge conflict, review them before proceeding; do not discard them blindly.
3. Open the same local repository in RStudio. Confirm that the R working directory is the repository root:

   ```r
   getwd()
   file.exists("_quarto.yml")
   ```

   The second command should return `TRUE`.

### Edit, preview, and render

1. Edit the relevant `.qmd`, CSS, YAML, or supporting source file. Save with **Cmd + S**.
2. Optionally preview the website from the R Console:

   ```r
   quarto::quarto_preview()
   ```

   Stop the preview when finished using RStudio's Stop button or `quarto::quarto_preview_stop()` in the R Console when available. If the Viewer reports a bad resource ID, stop the preview and render again; restart RStudio if needed.
3. Render the full website using **Build → Render Website** in RStudio or the R Console command below:

   ```r
   quarto::quarto_render()
   ```

4. Resolve any render errors before committing. Verify the affected page, navigation, and images locally. When editing the CV, check both the newly generated PDF and its web preview.

### Commit and publish

1. Open GitHub Desktop and review the changed files, including the rendered files in `docs/`.
2. Write a descriptive commit summary, for example `Update research projects` or `Update CV`.
3. Click **Commit to main**, then **Push origin**.
4. Check the repository's [Actions](https://github.com/mmaswood/mmaswood.github.io/actions) or [Pages settings](https://github.com/mmaswood/mmaswood.github.io/settings/pages) if deployment needs verification.
5. Open the public website and confirm that the changes appear. If necessary, refresh the browser or use a private browsing window to avoid cached content.

A commit records a version locally; pushing copies it to GitHub. Neither merely saving a file nor rendering it locally publishes the change. For a documentation-only change to this root `README.md`, rendering the website is unnecessary.

## 4. Common content updates

| Change | Source file or location |
| --- | --- |
| Homepage biography, research themes, and Contact section | `index.qmd` |
| Profile buttons (Google Scholar, ORCID, LinkedIn, CV, Email) | `index.qmd` (`about.links`) |
| Research projects | `research.qmd` |
| Publications and links | `publications.qmd` |
| Teaching information | `teaching.qmd` |
| CV content and website preview | `cv.qmd` |
| CV PDF typography, page margins, layout, and footer | `files/Manzur_Maswood_CV.qmd` |
| CV PDF entry formatting, section handling, and link styles | `files/_cv-print.lua` |
| Downloadable CV (generated output) | `docs/files/Manzur_Maswood_CV.pdf` |
| Navigation, theme, and site-wide options | `_quarto.yml` |
| Typography, spacing, colors, and layout | `styles.css` |
| Bootstrap theme font settings | `theme.scss` |
| Academic profile metadata | `structured-data.html` |
| Custom error page | `404.qmd` |

When changing professional profile URLs, update the visible links in `index.qmd` and the corresponding `sameAs` entries in `structured-data.html`. Keep plain URLs in YAML, not Markdown link syntax; align list items and their properties consistently. Keep contact information limited to public professional details; update it when the office or affiliation changes.

When changing academic status, affiliation, or research themes, review the homepage description and JSON-LD as well as visible text. When adding a new page, add its filename to `project.render` in `_quarto.yml` and update navigation if appropriate. CV content updates use the workflow in the next section.

## 5. Curriculum vitae (CV)

### How the two Quarto files work

The CV has one source for its content and a separate PDF layout. Edit the top-level `cv.qmd` for routine updates, including Education, Journalism Experience, research, publications, teaching, awards, professional affiliations, and references. The PDF layout file `files/Manzur_Maswood_CV.qmd` reads that same content through the Quarto include at its end.

```markdown
{{< include ../cv.qmd >}}
```

The Lua filter `files/_cv-print.lua` converts the Markdown sections and dated entries into the two-column PDF layout. The bundled fonts in `files/_fonts/` provide TeX Gyre Pagella for the PDF. Keep the font files and their license in the repository so the layout can be reproduced on another computer.

### Updating the CV content

1. Open the root `cv.qmd` in RStudio and edit the entries. Keep `##` headings for sections and preserve the contact block at the top.
2. For entries with right-aligned dates, use a middle dot (`·`) between the entry title and its date. Keep a blank line between entries. Use a trailing backslash for an intentional line break within an entry.
3. Save and select **Build → Render Website** or run `quarto::quarto_render()` in the R Console.
4. Review `docs/files/Manzur_Maswood_CV.pdf` for content, pagination, wrapping, and links. Preview the website's CV page on desktop and mobile.
5. Commit the source change and generated outputs in GitHub Desktop, then push.

The generated web page is `docs/cv.html`. The generated PDF is `docs/files/Manzur_Maswood_CV.pdf`, which is available publicly at <https://www.maswood.study/files/Manzur_Maswood_CV.pdf>. The website preview and both buttons reference that PDF. You no longer need to replace a PDF manually in the source `files/` folder.

### PDF design and formatting

The current PDF uses US Letter paper, TeX Gyre Pagella at approximately 10 pt, approximately 12 pt line spacing, a narrow column of small-cap section labels, and a wider column for entries. Dates are aligned to the right, and publications and conference presentations use hanging indents. Journalism Experience follows Education.

- Change the font, margins, spacing, or footer in `files/Manzur_Maswood_CV.qmd`.
- Change the formatting of entries, section labels handled by the filter, or special treatment of links in `files/_cv-print.lua`.
- Change section content, dates, wording, and intentional line breaks in `cv.qmd`.

### Desktop and mobile preview

The HTML code block in `cv.qmd` contains the **Download CV (PDF)** and **Open in new tab** buttons, the preview styling, and the responsive viewer. It also hides the duplicate HTML CV text on the website while allowing Quarto to use that content to generate the PDF.

- Desktop uses the browser's embedded PDF viewer (`cv-pdf-desktop`).
- Mobile uses PDF.js (`cv-pdf-mobile`) to render each page as a canvas scaled to the available width. This resolves the clipping observed in iPhone Safari's embedded PDF viewer. All pages load from the generated PDF, so the preview follows future CV updates automatically.
- The mobile viewer loads the pinned PDF.js library and its worker from jsDelivr only when needed. The current script references version `6.5.438`. When updating PDF.js, keep the main library and worker on the same version and test the mobile preview again.
- Both buttons remain available on every device. The full PDF in a separate tab provides selectable text, working document hyperlinks, and the browser's native zoom controls.

### Required render configuration

Keep `cv.qmd` and `files/Manzur_Maswood_CV.qmd` in the `project.render` list of the website's `_quarto.yml`. The PDF is a rendered output, so the old static resource entry `files/Manzur_Maswood_CV.pdf` is no longer needed. Retain the existing resource entries for the other website assets and custom domain.

## 6. Configuration that must be preserved

### Quarto and GitHub Pages

- Quarto project type: `website`.
- Output directory: `docs`.
- Publishing branch: `main`; folder: `/docs`.
- Keep the explicit render list, including `404.qmd`, `cv.qmd`, and `files/Manzur_Maswood_CV.qmd`. Keep the resource entries for the favicon, optimized portrait, and `CNAME`.
- Keep `site-url` set to `https://www.maswood.study`.
- Keep `.nojekyll` in the published directory; Quarto-generated resources need to be served without Jekyll processing.
- Both root `CNAME` and generated `docs/CNAME` should contain the single line `www.maswood.study`. Listing the root `CNAME` as a project resource preserves it during rendering.

### Theme, navigation, and layout

The current configuration uses the Cosmo theme with a small Sass override, plus `styles.css`. The relevant excerpts of `_quarto.yml` are shown below; merge these into the existing sections rather than replacing the full configuration.

```yaml
website:
  search: false

format:
  html:
    theme:
      - cosmo
      - theme.scss
    css: styles.css
    include-after-body:
      - analytics.html
      - accessibility.html
    toc: false
    smooth-scroll: true
    lang: en
    hide-description: true
```

`theme.scss` contains:

```scss
/*-- scss:defaults --*/
$web-font-path: false;
$font-family-sans-serif: -apple-system, BlinkMacSystemFont,
  "Segoe UI", Arial, sans-serif;
```

This disables the external Source Sans Pro Google Fonts import while retaining Cosmo and the existing system-font design. Internal site search is intentionally disabled to avoid loading its three JavaScript libraries. This does not disable Google indexing. Old generated assets or search configuration markup can remain without being loaded by the current page. Do not edit generated Bootstrap files directly.

The final intended desktop homepage layout (at widths of 992 px and above) uses a 350 px profile column and a flexible content column within a maximum 1,100 px container. The profile column uses `padding: 0 0.5rem 0 2rem` to bring the centered profile toward the divider; the content column uses `padding: 0 0 0 1.75rem` for comfortable reading space. The portrait remains 16em wide in the homepage configuration, with a smaller mobile maximum in CSS. Keep the two-row profile-link arrangement, reduced vertical spacing below the affiliation, and the mobile stacked layout. The Contact section belongs at the bottom of the homepage, not in a separate navigation tab.

### Domain and HTTPS

| Setting | Current intended configuration |
| --- | --- |
| Canonical website | `https://www.maswood.study/` |
| GitHub Pages custom domain | `www.maswood.study` |
| HTTPS enforcement | Enabled |
| Cloudflare `www` CNAME | `mmaswood.github.io` — DNS only (gray cloud) |
| Cloudflare root A record | `192.0.2.1` — proxied (orange cloud), redirect-only placeholder |
| Root domain redirect | Permanent redirect to `https://www.maswood.study/` (preserve paths and query strings if configured) |

Do not change these records during routine content updates. The root domain is intentionally managed by Cloudflare for redirects while `www` is served directly by GitHub Pages. Preserve the domain ownership verification records and unrelated email DNS records. Avoid removing and re-adding the custom domain merely to troubleshoot a pending DNS check.

## 7. SEO, analytics, and accessibility

- **Search Console:** The domain property and sitemap were configured. Sitemap URL: <https://www.maswood.study/sitemap.xml>. Use URL Inspection for important new or substantially changed pages; repeated indexing requests are unnecessary.
- **Legacy URLs:** Preserve existing `aliases:` entries in the `.qmd` headers when updating pages. If changing URLs, verify that old links still reach the intended destination. Quarto aliases are generated HTML redirects, not necessarily server-side HTTP 301 redirects.
- **Structured data:** `structured-data.html` is included in `index.qmd` only. It contains the homepage canonical link, a portrait preload, and JSON-LD `ProfilePage` / `Person` metadata, including academic affiliation, research interests, and academic profile links (Google Scholar, ORCID, and LinkedIn). Do not include the homepage canonical tag globally; other pages should not declare the homepage as their canonical URL.
- **Social sharing:** Quarto generates Open Graph and Twitter metadata. The existing `portrait.jpg` serves as the social preview image. A dedicated banner is optional and has not been implemented.
- **Analytics:** Cloudflare Web Analytics is installed manually through `analytics.html` because `www` is DNS-only. Keep it included under `format.html.include-after-body`. Verify actual data collection in Cloudflare; the presence of the script alone does not prove that data is received.
- **Accessibility:** `styles.css` includes the footer contrast and square portrait aspect-ratio fixes. `accessibility.html` removes an inappropriate `role="menu"` attribute from the Quarto mobile navigation button at runtime. Keep both after-body includes (`analytics.html` and `accessibility.html`). Reassess the workaround after upgrading Quarto; remove it only after verifying the generated navigation markup and behavior.
- **Error page:** Keep `404.qmd` in the render list and verify that `docs/404.html` is produced. It does not belong in the main navigation.

### Portrait maintenance

The optimized JPEG is 800 × 800 pixels and approximately 92.52 KiB, reduced from an original PNG of approximately 2,109.21 KiB. If replacing the portrait, preserve its square aspect ratio or update the aspect-ratio rule accordingly. Keep the original high-resolution photograph backed up separately. Update image references in `index.qmd`, `_quarto.yml`, and `structured-data.html` together if the filename changes, including the preload link. Do not use a large original as the live homepage image unnecessarily.

## 8. Troubleshooting commands

Run **R code in the R Console** and shell commands in the **RStudio Terminal**. They are not interchangeable.

### R Console

```r
# Confirm the project directory and available Quarto executable
getwd()
quarto::quarto_path()

# Rebuild website
quarto::quarto_render()

# Check critical rendered files
file.exists(file.path("docs", c("index.html", "404.html", "CNAME",
                               "robots.txt", "sitemap.xml", ".nojekyll")))

# Verify the CV page and generated PDF exist after rendering
file.exists(c("docs/cv.html", "docs/files/Manzur_Maswood_CV.pdf"))
file.info("docs/files/Manzur_Maswood_CV.pdf")$mtime

# Verify homepage metadata and portrait references
html <- readLines("docs/index.html", warn = FALSE)
grep('rel="canonical"', html, value = TRUE, fixed = TRUE)
grep("application/ld+json", html, value = TRUE, fixed = TRUE)
grep("portrait.jpg", html, value = TRUE, fixed = TRUE)

# Verify external search libraries are not referenced
# Expected: character(0); search configuration markup alone is harmless.
grep("quarto-search\\.js|autocomplete\\.umd\\.js|fuse\\.min\\.js",
     html, value = TRUE)

# Check the active Bootstrap stylesheet for an external Google Fonts import
# Expected: FALSE (do not scan obsolete generated stylesheets).
bootstrap_line <- grep('id="quarto-bootstrap"', html, value = TRUE)
bootstrap_path <- sub('.*href="([^"]+)".*', "\\1", bootstrap_line)
bootstrap_css <- readLines(file.path("docs", bootstrap_path), warn = FALSE)
any(grepl("fonts.googleapis.com", bootstrap_css, fixed = TRUE))

# Check the published homepage for updated portrait references
grep("portrait", readLines("https://www.maswood.study/", warn = FALSE),
     value = TRUE)

# Check analytics on all five primary pages
pages <- c("index", "research", "publications", "teaching", "cv")
sapply(pages, function(page) {
  any(grepl("cloudflareinsights.com/beacon.min.js",
            readLines(paste0("docs/", page, ".html"), warn = FALSE),
            fixed = TRUE))
})
```

On the original Mac setup, Quarto was bundled with RStudio. The Terminal could not locate the `quarto` command because it was not on its PATH. Use `quarto::quarto_render()` in the R Console instead. There is no need to install a second Quarto executable solely for this reason.

### Terminal

```bash
# Repository and synchronization status
git status
git fetch origin
git status

# Confirm source and published custom domain
cat CNAME
cat docs/CNAME

# Search source files for outdated portrait references
grep -n 'portrait.png' *.qmd *.yml *.html *.css

# Public DNS checks
dig www.maswood.study CNAME +short
dig www.maswood.study A +short
dig maswood.study A +short

# Public HTTP and HTTPS checks
curl -I https://www.maswood.study/
curl -I https://maswood.study/
curl -I http://maswood.study/
curl -I http://www.maswood.study/
```

Expected results:

- `www` CNAME resolves to `mmaswood.github.io`; the A lookup includes GitHub Pages IPs (`185.199.108.153` through `185.199.111.153`). The root domain resolves to Cloudflare addresses, which can change.
- The canonical HTTPS homepage returns HTTP `200`. The three other address variations permanently redirect to the canonical HTTPS URL (previously verified as `301`).
- Both CNAME files contain `www.maswood.study`.
- After committing, pushing, and fetching, `git status` should report a clean working tree and synchronization with `origin/main`.

### Common problems

| Symptom | First action |
| --- | --- |
| `unexpected symbol in "quarto render"` | Use `quarto::quarto_render()` in the R Console. |
| `bash: quarto: command not found` | Use the bundled Quarto through the R Console; inspect `quarto::quarto_path()`. |
| Website updates not visible | Check save, render, commit, push, and deployment in that order. |
| GitHub Desktop shows no changes | Check that RStudio is editing the same repository, and that the files were saved. |
| Render fails | Read the first relevant error; check YAML indentation, paths, and missing files. Use `rmarkdown::yaml_front_matter("index.qmd")` to check homepage YAML if the package is installed. |
| CV PDF is missing or outdated | Check that `files/Manzur_Maswood_CV.qmd` is in `project.render`, its include points to `../cv.qmd`, and the PDF is present in `docs/files/` after a full render. |
| CV PDF uses an unexpected font | Check the bundled font folder `files/_fonts/` and the `mainfont` and `font-paths` settings in the PDF layout file. |
| Mobile CV preview is blank, clipped, or displays a fallback message | Confirm the PDF opens using the top buttons, then check the PDF.js script and mobile-specific styles in `cv.qmd`. Render, publish, and reload. If using a content blocker or if the CDN is temporarily unavailable, the direct PDF links provide access. |
| Viewer: Bad resource ID | Stop the preview, save source files, render again, and restart RStudio if necessary. A Viewer error alone does not establish a failed render. |
| Google Fonts or search still appears | Check resources actually referenced by the generated homepage; older files in `docs/site_libs/` may not be loaded. |
| Custom domain not working | Check `docs/CNAME`, GitHub Pages settings, public DNS, and HTTP redirects before changing DNS. |
| Old social preview | Refresh the platform's cached metadata using its inspection tool. |
| No analytics data | Check live script inclusion and manual analytics settings; browser blockers may affect reporting. |
| Unexpected Git conflict | Stop and review the conflict before merging; do not force-push or discard local files. |

## 9. Validation tools

- [Google Search Console](https://search.google.com/search-console): indexing and sitemap status.
- [Google Rich Results Test](https://search.google.com/test/rich-results): profile structured data eligibility.
- [Schema.org Validator](https://validator.schema.org/): structured data syntax and vocabulary.
- [PageSpeed Insights](https://pagespeed.web.dev/): mobile and desktop performance, accessibility, and basic SEO.
- [LinkedIn Post Inspector](https://www.linkedin.com/post-inspector/): social sharing metadata.
- [Facebook Sharing Debugger](https://developers.facebook.com/tools/debug/): social preview and cached metadata.
- [Cloudflare dashboard](https://dash.cloudflare.com/): DNS, redirect rules, and Web Analytics.

Custom 404 test: <https://www.maswood.study/nonexistent-page-test>. It should show the website's custom error page and return HTTP 404.

### Performance history (December 3–4, 2026)

| Milestone | Mobile Lighthouse performance |
| --- | ---: |
| Original website | 66 |
| After JPEG optimization | 92 |
| After accessibility and layout stabilization | 92 |
| Later test before disabling search | 80 |
| After disabling internal search | 85 |
| After removing external Google Fonts | 86 |

The latest reported mobile performance score is **86**; the highest observed score is **92**. The original LCP was 14.4 seconds; one optimized run measured LCP 3.0 seconds, FCP 2.3 seconds, total blocking time 0 ms, CLS 0.012, and Speed Index 2.3 seconds. A later test measured CLS 0. These metrics are from different runs; do not treat them as a single final benchmark. Accessibility, Best Practices, and SEO reached 100 in earlier reported tests; updated category scores were not provided with the latest performance-only result. The original desktop performance score was 100.

These are simulated homepage results, not site-wide or real-user measurements. Individual runs vary, and the score differences do not establish the isolated causal effect of each optimization. The portrait was reduced by approximately 95.6%. Internal search libraries and the Google Fonts import were verified absent from the active local generated page or stylesheet. Further changes to core Bootstrap dependencies are not planned; maintainability and functionality take priority over a perfect score. Automated accessibility checks do not establish full compliance.

### Periodic follow-up checks

- GitHub Pages: DNS validation subsequently passed. Recheck the custom domain, HTTPS, and redirects after any domain configuration change.
- Search Console: the submitted pages were reported as indexed. Periodically check indexing and sitemap status and verify structured-data eligibility if needed.
- Cloudflare: Web Analytics was reported to be collecting traffic. Review visitor activity periodically.
- Social sharing: LinkedIn preview was verified; refresh Facebook's cached metadata if it still shows the old Google Sites version.
- Check real-user performance when sufficient data becomes available. Test after meaningful design changes, not after every small text edit.
- Email DNS: review the possible duplicate DMARC records separately; do not alter email settings as part of routine website maintenance.

## 10. Backups and safe maintenance

- Commit and push meaningful changes regularly, including source and generated files.
- GitHub stores pushed history; uncommitted or unpushed work is not backed up there. Keep a separate backup of important originals and the local project as appropriate.
- To move to another computer, clone the existing repository through GitHub Desktop and open that clone in RStudio. Do not create a new unrelated repository. Confirm Quarto is available before rendering.
- If GitHub Desktop is signed out, sign back into the existing account rather than creating another repository.
- Use GitHub Desktop's history and revert functionality to undo a problematic published commit safely. Avoid destructive Git commands, force-pushing, or deleting the repository.
- This repository is intended for public website content. Do not commit passwords, private research data, API credentials, unpublished sensitive documents, or private notes. `.gitignore` should exclude local-only files without excluding the published `docs/` folder.

## 11. Further documentation

- [Quarto websites](https://quarto.org/docs/websites/)
- [Quarto publishing to GitHub Pages](https://quarto.org/docs/publishing/github-pages.html)
- [Quarto PDF with Typst](https://quarto.org/docs/output-formats/typst.html)
- [PDF.js documentation](https://mozilla.github.io/pdf.js/)
- [GitHub Pages documentation](https://docs.github.com/en/pages)
- [Cloudflare Web Analytics documentation](https://developers.cloudflare.com/web-analytics/)

---

Maintenance guide updated December 6, 2026, incorporating the generated CV PDF, desktop and mobile preview, and reported website status. Historical performance results are retained from December 3–4, 2026. The complete live repository was not independently audited, so use the current source files to confirm configuration details if they change. Update this README when the site's architecture or publishing workflow changes.
