# Business email DNS

Do the signup as **business email with an existing domain**. Verify the domain with a TXT record
added by hand in the DNS provider (don't grant the mail provider DNS access).

## Zoho Mail (India data centre shown — use `zoho.com` / `zoho.eu` hosts for other regions)

| Type | Name | Value | Priority |
|---|---|---|---|
| TXT | `@` | `zoho-verification=zbXXXXXXXX.zmverify.zoho.in` | |
| MX | `@` | `mx.zoho.in` | 10 |
| MX | `@` | `mx2.zoho.in` | 20 |
| MX | `@` | `mx3.zoho.in` | 50 |
| TXT | `@` | `v=spf1 include:zoho.in ~all` | |
| TXT | `zmail._domainkey` | `v=DKIM1; k=rsa; p=…` (copy exactly from Zoho) | |
| TXT | `_dmarc` | `v=DMARC1; p=none; rua=mailto:postmaster@example.com; adkim=r; aspf=r` | |

## Google Workspace

MX `smtp.google.com` (priority 1), SPF `v=spf1 include:_spf.google.com ~all`, DKIM from Admin
console (`google._domainkey`), same DMARC.

## Rules

- Only **one** SPF TXT record per domain — merge includes if several services send mail.
- Cloudflare: mail records must be **DNS only** (grey cloud), never proxied.
- Check: `dig +short MX example.com`, `dig +short TXT example.com`, `dig +short TXT zmail._domainkey.example.com`.
- Providers cache "not found" for up to ~30 min — re-check later rather than re-adding records.
- Test: send from an outside mailbox (Gmail) and confirm arrival; reply back.
- After 2–3 weeks of clean DMARC reports move to `p=quarantine`.
