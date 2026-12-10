#!/usr/bin/env bash
# Live launch audit for a website: the 8 launch checks plus SSL, headers and private paths.
# Usage: launch_audit.sh example.com [extra-private-path ...]
# Needs: curl, dig. Read-only: it only sends GET/HEAD requests and DNS lookups.
set -u
D="${1:?usage: launch_audit.sh example.com [private-path ...]}"
shift
BASE="https://$D"
PRIVATE=(".git/config" "wrangler.jsonc" ".dev.vars" ".env" "worker/index.js" "_src/" "$@")
pass=0; fail=0; warn=0
ok()   { printf '  \033[32m✔\033[0m %s\n' "$*"; pass=$((pass+1)); }
bad()  { printf '  \033[31m✘\033[0m %s\n' "$*"; fail=$((fail+1)); }
note() { printf '  \033[33m•\033[0m %s\n' "$*"; warn=$((warn+1)); }
hdr()  { printf '\n\033[1m%s\033[0m\n' "$*"; }
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$1"; }

TXT=$(dig +short TXT "$D" 2>/dev/null)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

hdr "1. Google Search Console"
if grep -q 'google-site-verification' <<<"$TXT"; then ok "DNS TXT google-site-verification found"
elif curl -s --max-time 15 "$BASE/" | grep -qi 'name="google-site-verification"'; then ok "meta google-site-verification found"
else note "no DNS/meta verification seen (may be verified another way) — confirm in Search Console"; fi

hdr "4. robots.txt"
ROBOTS=$(curl -s --max-time 15 "$BASE/robots.txt")
if [ "$(code "$BASE/robots.txt")" = 200 ]; then
  ok "robots.txt returns 200"
  grep -qi '^sitemap:' <<<"$ROBOTS" && ok "Sitemap line present" || bad "no Sitemap: line"
  grep -qiE '^disallow:\s*/\s*$' <<<"$ROBOTS" && bad "Disallow: / blocks the whole site" || ok "site not blocked"
else bad "robots.txt missing"; fi

hdr "5. One canonical origin"
for u in "http://$D/" "http://www.$D/" "https://www.$D/"; do
  r=$(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' --max-time 15 "$u")
  case "$r" in
    "301 $BASE/"|"308 $BASE/") ok "$u → $r" ;;
    000*) note "$u unreachable (no DNS record?)" ;;
    *) bad "$u → $r (want 301 $BASE/)" ;;
  esac
done
r=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "http://$D/x?q=1" ; echo " $(curl -s -o /dev/null -w '%{redirect_url}' "http://$D/x?q=1")")
grep -q "$BASE/x?q=1" <<<"$r" && ok "path and query kept on redirect" || note "redirect drops path/query: $r"

hdr "6. sitemap.xml"
SM=$(curl -s --max-time 15 "$BASE/sitemap.xml")
URLS=$(grep -o '<loc>[^<]*' <<<"$SM" | sed 's/<loc>//')
N=$(grep -c . <<<"$URLS")
if [ -n "$URLS" ]; then
  ok "sitemap has $N URLs"
  if command -v python3 >/dev/null; then
    python3 -c "import sys,xml.dom.minidom;xml.dom.minidom.parseString(sys.stdin.read())" <<<"$SM" 2>/dev/null && ok "valid XML" || bad "sitemap is not valid XML"
  fi
else bad "sitemap.xml missing or empty"; URLS="$BASE/"; fi

hdr "3 + 7. Pages: status, noindex, titles, descriptions, analytics"
i=0
while read -r u; do
  [ -z "$u" ] && continue; i=$((i+1))
  c=$(curl -s -o "$TMP/$i.html" -w '%{http_code}' --max-time 20 "$u")
  t=$(grep -o '<title>[^<]*' "$TMP/$i.html" | head -1 | sed 's/<title>//')
  d=$(grep -oi 'name="description" content="[^"]*' "$TMP/$i.html" | head -1 | sed 's/.*content="//')
  ni=$(grep -ciE '<meta name="robots" content="[^"]*noindex' "$TMP/$i.html")
  printf '%s\t%s\t%s\t%s\t%s\n' "$c" "$ni" "$u" "$t" "$d" >> "$TMP/pages.tsv"
done <<<"$URLS"
awk -F'\t' '$1!=200{print "  \033[31m✘\033[0m " $3 " returns " $1}' "$TMP/pages.tsv"
B=$(awk -F'\t' '$1!=200' "$TMP/pages.tsv" | wc -l | tr -d ' '); [ "$B" = 0 ] && ok "all sitemap URLs return 200" || fail=$((fail+B))
NI=$(awk -F'\t' '$2>0{print $3}' "$TMP/pages.tsv")
[ -z "$NI" ] && ok "no sitemap page is noindex" || { bad "noindex pages in sitemap:"; sed 's/^/      /' <<<"$NI"; }
c404=$(code "$BASE/this-page-should-not-exist-$$")
[ "$c404" = 404 ] && ok "unknown URL returns 404" || bad "unknown URL returns $c404 (soft 404?)"
curl -s "$BASE/this-page-should-not-exist-$$" | grep -qi 'noindex' && ok "404 page is noindex" || note "404 page has no noindex"
NT=$(awk -F'\t' '$4==""' "$TMP/pages.tsv" | wc -l | tr -d ' '); [ "$NT" = 0 ] && ok "every page has a title" || bad "$NT pages without <title>"
ND=$(awk -F'\t' '$5==""' "$TMP/pages.tsv" | wc -l | tr -d ' '); [ "$ND" = 0 ] && ok "every page has a meta description" || bad "$ND pages without meta description"
DT=$(cut -f4 "$TMP/pages.tsv" | grep . | sort | uniq -d); [ -z "$DT" ] && ok "titles unique" || { bad "duplicate titles:"; sed 's/^/      /' <<<"$DT"; }
DD=$(cut -f5 "$TMP/pages.tsv" | grep . | sort | uniq -d); [ -z "$DD" ] && ok "descriptions unique" || { bad "duplicate descriptions:"; sed 's/^/      /' <<<"$DD"; }
awk -F'\t' 'length($4)>65{print "  \033[33m•\033[0m long title (" length($4) "): " $4}' "$TMP/pages.tsv"
awk -F'\t' '$5!="" && (length($5)<70 || length($5)>165){print "  \033[33m•\033[0m description length " length($5) ": " $3}' "$TMP/pages.tsv"
NC=$(for f in "$TMP"/[0-9]*.html; do grep -q 'rel="canonical"' "$f" || echo x; done | wc -l | tr -d ' ')
[ "$NC" = 0 ] && ok "every page has a canonical" || bad "$NC pages without canonical"

hdr "2. Analytics"
A=$(cat "$TMP"/[0-9]*.html | grep -oE 'G-[A-Z0-9]{6,}|cloudflareinsights|plausible\.io|umami|posthog' | sort -u | tr '\n' ' ')
[ -n "$A" ] && ok "analytics found: $A" || bad "no analytics tag found on pages"
MISS=$(for f in "$TMP"/[0-9]*.html; do grep -qE 'G-[A-Z0-9]{6,}|cloudflareinsights|plausible|umami|posthog' "$f" || echo x; done | wc -l | tr -d ' ')
[ -n "$A" ] && { [ "$MISS" = 0 ] && ok "tag on every page" || bad "$MISS pages without the tag"; }

hdr "8. Bing Webmaster Tools"
if grep -q 'msvalidate\|bing' <<<"$TXT" || [ "$(code "$BASE/BingSiteAuth.xml")" = 200 ] || grep -qi 'msvalidate.01' "$TMP/1.html"; then
  ok "Bing verification found"
else note "no Bing verification on the site — fine if imported from Search Console; confirm in bing.com/webmasters"; fi

hdr "Security and hygiene"
exp=$(echo | openssl s_client -servername "$D" -connect "$D:443" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
[ -n "$exp" ] && ok "SSL valid until $exp" || bad "could not read SSL certificate"
H=$(curl -sI --max-time 15 "$BASE/")
for h in x-content-type-options referrer-policy; do grep -qi "^$h:" <<<"$H" && ok "header $h" || note "missing header $h"; done
grep -qi '^strict-transport-security:' <<<"$H" && ok "HSTS on" || note "no HSTS (enable in Cloudflare SSL/TLS → Edge certificates once stable)"
for p in "${PRIVATE[@]}"; do
  c=$(code "$BASE/$p"); [ "$c" = 404 ] || [ "$c" = 403 ] && ok "/$p not public ($c)" || bad "/$p is reachable ($c)"
done
grep -q 'v=spf1' <<<"$TXT" && ok "SPF record (email)" || note "no SPF record — set up email DNS if the domain sends mail"
[ -n "$(dig +short MX "$D")" ] && ok "MX records (email)" || note "no MX records"
[ -n "$(dig +short TXT "_dmarc.$D")" ] && ok "DMARC record" || note "no DMARC record"

printf '\n\033[1mResult:\033[0m %d passed, %d failed, %d to check by hand\n' "$pass" "$fail" "$warn"
[ "$fail" = 0 ]
