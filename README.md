# website-launch — a Claude Code skill

Launching a website is more than deploying it. This skill takes a static business site from
"files on disk" to **live, indexed, measured and verified**, and ends with a script that proves it.

## What it covers

| Phase | What happens |
|---|---|
| Site basics | icons, manifest, OG image, **system / light / dark** theme with no flash |
| SEO | unique titles + descriptions, canonical, robots/noindex, Open Graph, JSON-LD, sitemap, robots.txt |
| Hosting | **Cloudflare Workers static assets**, custom domain, `http`/`www` → one `https` origin (301), security headers, private files kept out |
| Domain & DNS | Cloudflare Registrar, DNS clean-up |
| Email | Zoho / Google Workspace: MX, SPF, DKIM, DMARC, test mail |
| Search engines | Google Search Console (DNS verify, sitemap, indexing), Bing Webmaster Tools (GSC import + sitemap) |
| Analytics | **GA4** (or Cloudflare Web Analytics), production-only tag, privacy-policy section, Search Console ↔ GA4 link |
| Local | Google Business Profile checklist |
| Audit | `launch_audit.sh` — the 8 launch checks + SSL, headers, private paths, email DNS |

## The 8-point launch checklist

1. Google Search Console set up
2. Analytics installed
3. `noindex` only where intended
4. `robots.txt` present, points to the sitemap
5. `www` / `http` redirect to one canonical version
6. XML sitemap generated and submitted
7. Unique title tag and meta description on every page
8. Site submitted to Bing Webmaster Tools

## Install

```bash
claude plugin marketplace add itrunks/website-launch-skill
claude plugin install website-launch@website-launch-skill
```

Or copy `skills/website-launch/` into `~/.claude/skills/`.

Then ask Claude things like *"launch my website"*, *"add complete SEO"*, *"connect my domain and
set up Search Console and GA4"*, or *"run a launch audit on example.com"*.

## Run the audit on its own

```bash
skills/website-launch/scripts/launch_audit.sh example.com
```

Read-only (GET/HEAD requests and DNS lookups). Needs `curl`, `dig`, `openssl`; `python3` optional.
Exit code is non-zero when any check fails, so it can run in CI after a deploy.

## Safety

The skill never types passwords or verification codes — you sign in to Google, Cloudflare,
Zoho and Bing yourself. It asks before accepting terms, deleting anything, committing or pushing.

## Layout

```
skills/website-launch/
├── SKILL.md                 workflow
├── references/              theme, seo, email-dns, search-console, analytics, gotchas
├── templates/               wrangler.jsonc, worker/index.js, _headers, _redirects, assetsignore, snippets/
└── scripts/launch_audit.sh  live audit
```

## License

MIT
