# SEO checklist and patterns

## Per page

| Tag | Rule |
|---|---|
| `<title>` | Unique, ~50–60 chars, primary keyword first, brand last: `AI Agents for Support & Ops \| Brand` |
| meta description | Unique, ~120–155 chars, says what the page offers + where/for whom |
| canonical | Absolute URL of this exact page, same scheme/host/format everywhere (sitemap, OG, JSON-LD) |
| robots | `index, follow, max-image-preview:large, max-snippet:-1`; `noindex, follow` for 404/demo/internal |
| `og:*` / `twitter:*` | type, site_name, locale, title, description, url, image (1200×630), image:alt; `summary_large_image` |
| JSON-LD | one `<script type="application/ld+json">` with an `@graph` |
| `lang` | `<html lang="en">` |
| headings | one `<h1>` per page |

No canonical on the 404 page. A 404 served at arbitrary paths needs `<base href="/">` so its
relative asset links work.

## Keep SEO data in one table

```python
SITE_URL = "https://example.com"
SEO = {  # file: (title, description, breadcrumb name)
    "index.html":   ("Brand – What You Do in City", "…", "Home"),
    "pricing.html": ("Pricing – … | Brand", "…", "Pricing"),
}
NOINDEX = {"404.html", "demo.html"}
```

Generate head tags, sitemap and robots.txt from it so they never drift.

## JSON-LD graph

- Home: `Organization` (name, url, logo 512px, email, address locality/region/country,
  areaServed, knowsAbout) + `WebSite` + `WebPage`.
- Other pages: `WebPage` (isPartOf the WebSite, publisher the Organization) + `BreadcrumbList`.
- Services page: `ItemList` of `Service`. Product page: `SoftwareApplication`.
- Reuse ids: `"@id": "https://example.com/#org"`.

## sitemap.xml / robots.txt

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://example.com/</loc><lastmod>2026-01-01</lastmod><priority>1.0</priority></url>
</urlset>
```

```
User-agent: *
Allow: /

Sitemap: https://example.com/sitemap.xml
```

Only indexable pages in the sitemap. Every `<loc>` must return 200 (not a redirect).

## Validate before deploy

```bash
# duplicate titles / descriptions
grep -ho '<title>[^<]*' *.html | sort | uniq -d
grep -ho 'name="description" content="[^"]*' *.html | sort | uniq -d
# JSON-LD parses
python3 - <<'PY'
import re,json,glob
for f in glob.glob("*.html"):
    for m in re.findall(r'<script type="application/ld\+json">(.*?)</script>', open(f).read(), re.S):
        json.loads(m)
print("ok")
PY
# sitemap is valid XML
python3 -c "import xml.dom.minidom,sys;xml.dom.minidom.parse('sitemap.xml');print('ok')"
```
