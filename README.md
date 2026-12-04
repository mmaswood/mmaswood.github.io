# Academic Website — Manzur H. Maswood

Personal academic website for research, publications, teaching, and curriculum vitae.

**Live website:** <https://www.maswood.study/>  
**Repository:** <https://github.com/mmaswood/mmaswood.github.io>  
**Platform:** Quarto, GitHub Pages, and Cloudflare  
**Maintenance workflow:** RStudio and GitHub Desktop

## 1. Website architecture

The website is developed locally in RStudio using Quarto. Quarto converts the `.qmd` source files into static HTML in the `docs/` directory. Both source and rendered files are version-controlled in GitHub. GitHub Pages publishes the rendered files from the `main` branch, `/docs` folder. No separate web server or continuously running application is required.

Cloudflare manages DNS and the root-domain redirect. The `www` subdomain points directly to GitHub Pages. The website remains online when RStudio, GitHub Desktop, and the local computer are closed.

The current workflow deliberately uses local rendering rather than a custom GitHub Actions rendering workflow. GitHub Pages handles deployment after the rendered files are pushed.

## 2. Project structure

The following is the expected structure based on the current configuration. Some generated files and directories are omitted for clarity.

```text
mmaswood.github.io/
├── README.md                  # This maintenance guide
├── _quarto.yml                # Site-wide configuration
├── index.qmd                  # Home / academic profile
├── research.qmd               # Research agenda and projects
├── publications.qmd           # Publications
├── teaching.qmd               # Teaching
├── cv.qmd                     # Curriculum vitae page
├── 404.qmd                    # Custom page-not-found page
├── styles.css                 # Custom design and accessibility rules
├── CNAME                      # Source copy of custom domain
├── structured-data.html       # Homepage canonical, preload, and JSON-LD
├── analytics.html             # Cloudflare Web Analytics snippet
├── accessibility.html         # Quarto navigation ARIA workaround
├── images/
│   ├── portrait.jpg           # Optimized live portrait
│   ├── portrait.png           # Original portrait, if retained locally
│   └── favicon.png            # Browser icon
├── files/
│   └── Manzur_Maswood_CV.pdf   # Downloadable CV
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
    ├── search.json
    ├── images/
    ├── files/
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

   Stop the preview when finished (use RStudio's Stop button or interrupt the running process if necessary).
3. Render the full website from the R Console:

   ```r
   quarto::quarto_render()
   ```

4. Resolve any render errors before committing. Verify the affected page, navigation, and images locally.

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
| Homepage biography and research themes | `index.qmd` |
| Research projects | `research.qmd` |
| Publications and links | `publications.qmd` |
| Teaching information | `teaching.qmd` |
| CV page | `cv.qmd` |
| Downloadable CV | `files/Manzur_Maswood_CV.pdf` |
| Navigation, theme, and site-wide options | `_quarto.yml` |
| Typography, spacing, colors, and layout | `styles.css` |
| Academic profile metadata | `structured-data.html` |
| Custom error page | `404.qmd` |

When updating the CV PDF, replace the source PDF using the same filename to preserve existing links, then render and publish. When changing academic status, affiliation, or research themes, review the homepage description and JSON-LD as well as visible text. When adding a new page, add its filename to `project.render` in `_quarto.yml` and update navigation if appropriate.

## 5. Configuration that must be preserved

### Quarto and GitHub Pages

- Quarto project type: `website`.
- Output directory: `docs`.
- Publishing branch: `main`; folder: `/docs`.
- Keep the explicit render list, including `404.qmd`, and the resource entries for the CV, favicon, optimized portrait, and `CNAME`.
- Keep `site-url` set to `https://www.maswood.study`.
- Keep `.nojekyll` in the published directory; Quarto-generated resources need to be served without Jekyll processing.
- Both root `CNAME` and generated `docs/CNAME` should contain the single line `www.maswood.study`. Listing the root `CNAME` as a project resource preserves it during rendering.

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

## 6. SEO, analytics, and accessibility

- **Search Console:** The domain property and sitemap were configured. Sitemap URL: <https://www.maswood.study/sitemap.xml>. Use URL Inspection for important new or substantially changed pages; repeated indexing requests are unnecessary.
- **Legacy URLs:** Preserve existing `aliases:` entries in the `.qmd` headers when updating pages. If changing URLs, verify that old links still reach the intended destination. Quarto aliases are generated HTML redirects, not necessarily server-side HTTP 301 redirects.
- **Structured data:** `structured-data.html` is included in `index.qmd` only. It contains the homepage canonical link, a portrait preload, and JSON-LD `ProfilePage` / `Person` metadata, including academic affiliation, research interests, and academic profile links. Do not include the homepage canonical tag globally; other pages should not declare the homepage as their canonical URL.
- **Social sharing:** Quarto generates Open Graph and Twitter metadata. The existing `portrait.jpg` serves as the social preview image. A dedicated banner is optional and has not been implemented.
- **Analytics:** Cloudflare Web Analytics is installed manually through `analytics.html` because `www` is DNS-only. Keep it included under `format.html.include-after-body`. Verify actual data collection in Cloudflare; the presence of the script alone does not prove that data is received.
- **Accessibility:** `styles.css` includes the footer contrast and square portrait aspect-ratio fixes. `accessibility.html` removes an inappropriate `role="menu"` attribute from the Quarto mobile navigation button at runtime. Keep both after-body includes (`analytics.html` and `accessibility.html`). Reassess the workaround after upgrading Quarto; remove it only after verifying the generated navigation markup and behavior.
- **Error page:** Keep `404.qmd` in the render list and verify that `docs/404.html` is produced. It does not belong in the main navigation.

### Portrait maintenance

The optimized JPEG is 800 × 800 pixels and approximately 92.52 KiB, reduced from an original PNG of approximately 2,109.21 KiB. If replacing the portrait, preserve its square aspect ratio or update the aspect-ratio rule accordingly. Keep the original high-resolution photograph backed up separately. Update image references in `index.qmd`, `_quarto.yml`, and `structured-data.html` together if the filename changes, including the preload link. Do not use a large original as the live homepage image unnecessarily.

## 7. Troubleshooting commands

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

# Verify homepage metadata and portrait references
html <- readLines("docs/index.html", warn = FALSE)
grep('rel="canonical"', html, value = TRUE, fixed = TRUE)
grep("application/ld+json", html, value = TRUE, fixed = TRUE)
grep("portrait.jpg", html, value = TRUE, fixed = TRUE)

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
| Render fails | Read the first relevant error; check YAML indentation, paths, and missing files. |
| Custom domain not working | Check `docs/CNAME`, GitHub Pages settings, public DNS, and HTTP redirects before changing DNS. |
| Old social preview | Refresh the platform's cached metadata using its inspection tool. |
| No analytics data | Check live script inclusion and manual analytics settings; browser blockers may affect reporting. |
| Unexpected Git conflict | Stop and review the conflict before merging; do not force-push or discard local files. |

## 8. Validation tools

- [Google Search Console](https://search.google.com/search-console): indexing and sitemap status.
- [Google Rich Results Test](https://search.google.com/test/rich-results): profile structured data eligibility.
- [Schema.org Validator](https://validator.schema.org/): structured data syntax and vocabulary.
- [PageSpeed Insights](https://pagespeed.web.dev/): mobile and desktop performance, accessibility, and basic SEO.
- [LinkedIn Post Inspector](https://www.linkedin.com/post-inspector/): social sharing metadata.
- [Facebook Sharing Debugger](https://developers.facebook.com/tools/debug/): social preview and cached metadata.
- [Cloudflare dashboard](https://dash.cloudflare.com/): DNS, redirect rules, and Web Analytics.

Custom 404 test: <https://www.maswood.study/nonexistent-page-test>. It should show the website's custom error page and return HTTP 404.

### Performance baseline (December 3, 2026)

The final mobile Lighthouse test after the image, accessibility, and layout optimizations reported performance 92, LCP 3.0 seconds, FCP 2.3 seconds, total blocking time 0 ms, CLS 0.012, and Speed Index 2.3 seconds. Accessibility, Best Practices, and SEO scores were reported as 100. The original mobile performance score was 66, with LCP 14.4 seconds. These are simulated homepage results, not site-wide or real-user measurements. Future runs can vary; a perfect score is not necessary, and automated accessibility checks do not establish full compliance.

## 9. Backups and safe maintenance

- Commit and push meaningful changes regularly, including source and generated files.
- GitHub stores pushed history; uncommitted or unpushed work is not backed up there. Keep a separate backup of important originals and the local project as appropriate.
- To move to another computer, clone the existing repository through GitHub Desktop and open that clone in RStudio. Do not create a new unrelated repository. Confirm Quarto is available before rendering.
- If GitHub Desktop is signed out, sign back into the existing account rather than creating another repository.
- Use GitHub Desktop's history and revert functionality to undo a problematic published commit safely. Avoid destructive Git commands, force-pushing, or deleting the repository.
- This repository is intended for public website content. Do not commit passwords, private research data, API credentials, unpublished sensitive documents, or private notes. `.gitignore` should exclude local-only files without excluding the published `docs/` folder.

## 10. Further documentation

- [Quarto websites](https://quarto.org/docs/websites/)
- [Quarto publishing to GitHub Pages](https://quarto.org/docs/publishing/github-pages.html)
- [GitHub Pages documentation](https://docs.github.com/en/pages)
- [Cloudflare Web Analytics documentation](https://developers.cloudflare.com/web-analytics/)

---

Maintenance guide prepared December 4, 2026. Update this README when the site's architecture or publishing workflow changes.
