# Analytics

## Choose

| | GA4 | Cloudflare Web Analytics |
|---|---|---|
| Cost | Free | Free |
| Cookies / banner | Sets cookies → privacy-policy section (consent banner for EU visitors) | Cookie-less, no banner |
| Depth | Sources, conversions, funnels, Ads + Search Console link | Visits, pages, referrers, countries, Web Vitals |

## GA4 setup (browser, user signed in)

1. analytics.google.com → Admin → Create → Property. Name "<Brand> Website", reporting
   country/time zone and currency of the business.
2. Business details (industry, size) → objectives (e.g. Generate leads + Understand traffic) → Create.
3. Data collection → Web → URL `example.com`, stream name, Enhanced measurement on → Create.
4. Admin → Data streams → the stream → copy **Measurement ID `G-…`**.
   (The "Set up a Google tag" dialog can show a `GT-`/`GTM-` container id — don't use that.)
5. Optional tidy-up: Admin → Account details → rename the account (e.g. "Default Account for
   Firebase" → brand name). Saving does not change data-sharing settings.

## Install

Use `templates/snippets/ga4.html` in the shared `<head>`. It only loads on the production host,
so `localhost` / preview URLs never send hits. One copy per page.

## Privacy policy section

> **Analytics and cookies** — We use Google Analytics to understand how visitors find and use
> this website, such as which pages are viewed and where visits come from. Google Analytics sets
> cookies and processes data such as your IP address and device information on our behalf. We do
> not use it to identify you personally. You can block these cookies in your browser settings or
> with the Google Analytics opt-out add-on (https://tools.google.com/dlpage/gaoptout).

Add a cookie-consent banner (Consent Mode v2) if the site targets EU/UK visitors.

## Verify live

```js
performance.getEntriesByType('resource').map(r => r.name).filter(n => /google-analytics|googletagmanager/.test(n))
// expect …/gtag/js?id=G-… and …/g/collect?v=2&tid=G-…
```

Then GA → Reports → Realtime shows the visit within a minute. Standard reports fill in 24–48 h.

## Link Search Console

GA Admin → Product links → Search Console links → Link → Choose accounts → tick the domain
property → Confirm → Next → select the web stream → Next → Submit → "Link created".
Reports → Search Console → Queries / Google organic search traffic (publish the collection from
Reports → Library if it is not in the menu). Data arrives in 1–2 days.
