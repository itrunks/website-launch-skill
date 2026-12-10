# Google Search Console and Bing Webmaster Tools

## Google Search Console

1. search.google.com/search-console → Add property → **Domain** (covers http/https/www).
2. Copy the `google-site-verification=…` TXT value; add TXT `@` in DNS; click Verify.
   If it fails, wait (DNS negative caching up to ~30 min) and retry.
3. Sitemaps → submit `sitemap.xml` → status should become "Success".
4. URL inspection → home page → Request indexing.
5. After a week: Indexing → Pages for errors; Performance for queries.

## Bing Webmaster Tools

1. bing.com/webmasters → sign in (user) → **Import from Google Search Console**.
2. User approves Google's read-only consent screen.
3. The import usually does **not** carry the sitemap: Sitemaps → Submit
   `https://example.com/sitemap.xml` → "successfully submitted for processing".
4. Reports appear within ~48 h. Bing powers DuckDuckGo, Yahoo, Ecosia, ChatGPT search and
   Copilot results; its AI Performance report shows citations in AI answers.

## Optional

- IndexNow (Bing/Yandex instant re-crawl): host a key file and ping on deploy.
- Google Business Profile for local presence (see SKILL.md phase 8).
