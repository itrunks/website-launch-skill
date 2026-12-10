# Gotchas seen in real launches

| Symptom | Cause | Fix |
|---|---|---|
| `/` returns 404 on Workers | `html_handling: "none"` doesn't map `/` to `index.html` | `_redirects`: `/ /index.html 200` |
| `wrangler dev` loops/redirects to production | redirect worker sees `localhost`… or a custom host | `.dev.vars` with `DEV=1`, skip redirect when set |
| `_src/`, `wrangler.jsonc`, `.git` downloadable | assets dir is `.` | `.assetsignore` every non-public path; test they 404 |
| First requests after deploy 500 | edge propagation | retest after a minute before debugging |
| Custom domain SSL "pending" on another host | resolver cached NXDOMAIN (SOA negative TTL ~30 min) | wait; or host on Cloudflare where SSL is automatic |
| Firebase deploy "no site name" | multi-site project | add `"site": "<id>"` to firebase.json hosting |
| Mail provider says MX/DKIM "not detected" right after adding | provider's DNS cache | re-check after ~30 min |
| Bing import has no sitemap | import copies site only | submit sitemap manually |
| GA setup shows `GTM-…` id | new Google tag UI | copy the `G-…` id from Admin → Data streams |
| GA collects localhost hits | tag always loads | hostname guard in the snippet |
| Header overflows at 375px after adding a toggle | extra 38px button | reduce gaps, hide wordmark under ~420px |
| Light theme fails contrast | dark-theme accents reused | darker light-mode accent/dim/amber/green tokens |
| Renamed href breaks a build regex | sed on generated HTML | edit the generator, not the output |
