---
name: website-launch
description: Take a static business website from "files on disk" to a properly launched site — light/dark/system theme, complete SEO (unique titles and descriptions, canonical, Open Graph, JSON-LD, sitemap, robots, noindex), hosting on Cloudflare Workers static assets with a custom domain and one canonical https origin (www/http 301), security headers, business email DNS (Zoho/Google Workspace: MX, SPF, DKIM, DMARC), Google Search Console, Bing Webmaster Tools, Google Analytics 4 with a privacy-policy section, the Search Console ↔ GA4 link, and Google Business Profile. Ends with a live 8-point launch audit script. Use it whenever someone wants to launch, deploy, go live with, connect a domain to, "do SEO for", set up analytics / Search Console / Bing for, or run a pre-launch or post-launch checklist on a website — even if they only mention one of these steps, or say "website live பண்ணு", "SEO add பண்ணு", "domain connect பண்ணு".
---

# Website launch

A website is not launched when it deploys. It is launched when search engines can find it, every
URL resolves to one canonical address, visits are measured, email on the domain works, and a
check proves all of it on the live site. This skill does the whole path and verifies each step.

Work through the phases in order, skipping what already exists. **Check before building**: run
`scripts/launch_audit.sh <domain>` first on an existing site to see what is missing.

## Ground rules (always)

- **The user signs in, not you.** Google, Cloudflare, Zoho, Bing, Wrangler OAuth: open the page,
  ask the user to sign in, continue when they say done. Never type passwords or one-time codes.
- **Name the account before acting.** Before any Google / Cloudflare change, read which account is
  signed in and say it. If the user has several Google accounts (personal vs employer), confirm.
- **Prefer manual DNS verification** (add a TXT record yourself) over granting a third party
  write access to the DNS provider.
- **Ask before anything irreversible or outward-facing**: accepting terms, deleting a project,
  committing/pushing, buying a domain, publishing a Business Profile. Approval is per action.
- **Verify on the live site** with `curl` / the browser after every phase. Report what you saw.
- **Keep IDs out of public repos.** Measurement IDs and verification tokens are not secret, but
  account IDs, personal emails and API tokens are — never commit `.dev.vars` or `.env*`.

## Phase 1 — Site basics

1. **One build source.** Static HTML is ideal. If pages are generated (e.g. a Python/Node build
   script), keep shared head tags (icons, theme script, analytics, SEO) in one constant/function
   so every page gets them, including `404.html`.
2. **Icons**: `favicon.svg`, `favicon.ico` (48), `apple-touch-icon.png` (180), `icon-192.png`,
   `icon-512.png`, `maskable-512.png`, `site.webmanifest`, `og-image.png` (1200×630).
3. **Theme: system / light / dark** → `references/theme.md`. Default follows the OS; a 3-state
   toggle overrides it; an inline head script prevents a flash of the wrong theme. Check contrast
   in **both** themes (light palettes usually need darker accent text).
4. Pages a visitor needs: home, services/product, pricing (or "talk to sales"), about, contact,
   privacy policy, terms, a styled 404.

## Phase 2 — SEO on every page → `references/seo.md`

- Unique `<title>` (≈50–60 chars, brand at end) and meta description (≈120–155 chars) per page.
- `<link rel="canonical">` with the exact public URL (pick `.html` or clean URLs and stick to it).
- `<meta name="robots">`: `index, follow, max-image-preview:large` on public pages;
  `noindex, follow` on 404, demos, thank-you pages, internal tools.
- Open Graph + Twitter card tags with the 1200×630 image.
- JSON-LD: `Organization` + `WebSite` on home, `WebPage` + `BreadcrumbList` elsewhere,
  `Service` / `SoftwareApplication` where they fit.
- `sitemap.xml` lists only indexable pages; `robots.txt` = `Allow: /` + `Sitemap:` line.
- Validate: no duplicate titles/descriptions, JSON-LD parses, sitemap is valid XML.

## Phase 3 — Hosting on Cloudflare Workers (static assets)

Why Cloudflare: free SSL, CDN, DNS, registrar at cost, and the domain + hosting + DNS in one place.
Templates are in `templates/`:

| File | Purpose |
|---|---|
| `wrangler.jsonc` | assets dir `.`, `run_worker_first`, `html_handling: "none"`, `not_found_handling: "404-page"`, custom-domain routes for apex + www |
| `worker/index.js` | 301 `http://` and `www.` → `https://apex`, keeps path + query; skipped in local dev |
| `_redirects` | `/ /index.html 200` (needed with `html_handling: none`) and `/index.html / 301` |
| `_headers` | nosniff, Referrer-Policy, Permissions-Policy, cache for `/assets/*` |
| `.assetsignore` | keep source, config, `.git`, `*.md`, worker code out of the public upload |
| `.dev.vars` | `DEV=1` so `wrangler dev` doesn't redirect to production (git-ignored) |

Steps: `npx wrangler@4 login` (user approves in browser) → `npx wrangler@4 deploy` → check
`https://domain`, `http://domain`, `https://www.domain`, a private path (must be 404) and a missing
page (must show the 404 page). Gotchas → `references/gotchas.md`.

Keep the source in a **private GitHub repo**; hosting and repo are independent, so a lapsed
domain or host never loses the code. Commit and push only with the user's yes.

## Phase 4 — Domain and DNS

- Cheapest renewals: Cloudflare Registrar (at cost, no markup). Buying is the user's action.
- With the domain on Cloudflare, Workers custom domains create DNS + SSL automatically.
- If moving off another host, delete its old A/CNAME/TXT records so they don't conflict.

## Phase 5 — Business email → `references/email-dns.md`

Zoho Mail (free tier) or Google Workspace. Add verification TXT, MX (all priorities), SPF,
DKIM and DMARC (`p=none` first, `quarantine` after 2–3 clean weeks). Send a test from an outside
mailbox and confirm it arrives. Pick the provider's correct data-centre hosts (e.g. `zoho.in` vs
`zoho.com`).

## Phase 6 — Search engines → `references/search-console.md`

1. **Google Search Console**: Domain property, verify with a DNS TXT record, submit
   `sitemap.xml`, request indexing for the home page.
2. **Bing Webmaster Tools**: "Import from Google Search Console" (user approves read-only access),
   then **submit the sitemap manually** — the import often doesn't bring it. Bing also feeds
   DuckDuckGo, Yahoo, ChatGPT search and Copilot.

## Phase 7 — Analytics → `references/analytics.md`

- **Google Analytics 4** (detailed reports, conversions, Ads) or **Cloudflare Web Analytics**
  (cookie-less, no banner). Ask which.
- GA4: create property (time zone + currency of the business), web stream with Enhanced
  measurement, copy the **`G-XXXXXXXXXX` measurement ID from Admin → Data streams** (the setup
  dialog may show a `GT-`/`GTM-` tag id instead — use the `G-` id).
- Install with `templates/snippets/ga4.html`: loads only on the production hostname, so local
  previews never pollute data. Put it in the shared head so every page has it exactly once.
- Add an **"Analytics and cookies"** section to the privacy policy (template in the reference).
- Verify: on the live site `performance.getEntriesByType('resource')` shows a
  `google-analytics.com/g/collect?...tid=G-…` hit.
- **Link Search Console**: GA Admin → Product links → Search Console links → choose the domain
  property and the web stream. The "Search Console" report collection usually appears in
  Reports automatically; publish it from Reports → Library if not.

## Phase 8 — Google Business Profile (local businesses)

Needs from the user: storefront vs **service-area** (address hidden), full address + pincode,
phone (optional), service areas, primary + extra categories. Fill website, email, description from
the site. Verification (video, phone or postcard) is the user's step. Never invent an address.

## Phase 9 — Launch audit (the 8 checks)

Run `scripts/launch_audit.sh example.com`. It checks live:

1. Search Console verification present (DNS TXT `google-site-verification`)
2. Analytics tag on pages (GA4 / Cloudflare / Plausible)
3. `noindex` only where intended
4. `robots.txt` present and points to the sitemap
5. `http`/`www` → one canonical `https` origin with 301
6. `sitemap.xml` valid and every URL returns 200
7. Unique titles and meta descriptions
8. Bing verification present (`msvalidate` / BingSiteAuth or GSC import — reported as manual)

plus SSL, security headers, and private paths returning 404. Fix every ✗, then run it again.

## Wrap-up for the user

Report as a short table of the checks with ✅/❌, what changed, and what is still on the user
(sign-ins, verification, Business Profile details). Tell them indexing takes days to ~2 weeks and
to look at Search Console → Pages and GA → Realtime.
