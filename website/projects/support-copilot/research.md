# Support Copilot · REA evidence log

Date: 2026-10-25. Tool: REA `capture_browser_scenario`, Brave (headless, fresh profile, 1280x720, UTC, service workers blocked).
Actions: goto (wait for `load`) then idle wait. No clicks, no forms, no chats started. Events: network + frames; at end: URL + accessibility tree.
Counts are request events (not bytes). Playwright did not expose response sizes, so no byte figures are claimed.

## Captures

| # | URL | Idle wait | Requests | Failed | Hosts |
|---|-----|-----------|----------|--------|-------|
| 1 | https://www.intercom.com/ | 8 s | 142 | 12 | 10 |
| 2 | https://www.intercom.com/pricing | 25 s | 151 | 9 | 9 |
| 3 | https://www.zendesk.com/ (redirected to /in/) | 8 s | 418 | 25 | 36 |
| 4 | https://www.freshworks.com/freshdesk/ | 8 s | 179 | 1 | 9 |
| 5 | https://www.intercom.com/help/en/ (help center) | 6 s | 176 | 2 | 19 |
| 6 | https://support.zendesk.com/hc/en-us (help center) | 15 s | 141 | 15 | 19 |

## Requests by host (top)

1. intercom.com home: vercel.intercom.com 72, www.intercom.com 35, api-visitor-analytics.intercom.com 12, edge.sdk.awswaf.com 7, cdn.cookielaw.org 6, cdn.sanity.io 4, widget.intercom.io 2, googletagmanager 2, sentry 1, onetrust geolocation 1.
2. intercom.com/pricing: vercel.intercom.com 76, api-visitor-analytics.intercom.com 27, www.intercom.com 24, cdn.cookielaw.org 8, awswaf 7, googletagmanager 5, widget.intercom.io 2, sentry 1, onetrust 1.
3. zendesk.com: www.zendesk.com 210, web-assets.zendesk.com 70, cdn.cookielaw.org 20, cdn.segment.com 14, api.vector.co 12, googletagmanager 8, plus ~30 more ad/analytics hosts (Segment, Contentsquare, Marketo, 6sense, Reddit, Google Ads, Adobe). static.zdassets.com 2.
4. freshworks.com/freshdesk: www.freshworks.com 104, dam.freshworks.com 48, cdn-ukwest.onetrust.com 14, fast.wistia.com 4, optimizely 2, go.freshworks.com 2, geoip-js.com 2, googletagmanager 1.
5. intercom help center: intercom.help 65, static.intercomassets.com 52, cdn.cookielaw.org 12, downloads.intercomcdn.com 8, www.intercom.com 6, ad/retargeting hosts (doubleclick, adsrvr, casalemedia, rubicon, adnxs) ~20, widget.intercom.io 2.
6. zendesk help center: support.zendesk.com 44, cdn.cookielaw.org 22, cdn.segment.com 13, static.zdassets.com 10, web-assets.zendesk.com 10, googletagmanager 8, google-analytics 6, qualtrics 7, pendo 6, analytics.zdassets.com 2.

## Support-widget findings

- F1 Intercom Messenger loader: on all three intercom.com captures the only widget request before any interaction is a script from `widget.intercom.io/widget/<app id>` (2 request events, HTTP 200). That is 2 of 151 requests (1.3%) on /pricing.
- F2 Lazy messenger: even after a 25 s idle wait (capture 2) no messenger frame bundle, no messenger API host, no websocket and no launcher appeared in network or accessibility tree. Only about:blank child frames (null origin) attached. Interpretation: the heavy messenger loads later (on consent, on interaction, or by page config). Not verified which trigger; headless + no cookie consent may be the cause.
- F3 Zendesk help center loads the Zendesk messaging widget script `static.zdassets.com/z2-sunco-widget/z2-messaging-widget.js` (1 request, 200) next to help-center assets (`/hc/assets/...`). No launcher button or messaging iframe surfaced in the accessibility tree within 15 s.
- F4 zendesk.com marketing home did NOT load the Web Widget snippet; only `static.zdassets.com/customer_analytics_integration/.../cai.min.js` (analytics). Frames seen: a `CrossStorageClient` frame and a `cs-native-frame` (Contentsquare), www.zndsk.com frame.
- F5 freshworks.com/freshdesk: 0 Freshchat/widget requests in 8 s. A Cloudflare challenge-platform script and Marketo forms2 loaded. No chat launcher in the accessibility tree.
- F6 Widget weight vs page weight: on every page the support widget is the smallest slice. Marketing, consent (OneTrust on all 6 pages) and ad tags dominate: zendesk.com hit 36 hosts, 418 requests.
- F7 No websockets were opened on any page before interaction (0 websocket requests across all 6 captures).

## AI-assistant signals (accessibility tree text)

- intercom.com: button "Fin AI Agent", heading "Fin is the highest-performing AI agent", vendor copy claiming 76% average resolution rate across 12,000+ customers (vendor claim, not verified).
- intercom.com/pricing: heading "Fin AI Agent on all plans for $0.99 per outcome"; "Never pay if Fin can't answer"; slider "Fin AI Agent resolution rate" defaulting to 76; Fin Voice $1.99 per voice outcome.
- zendesk.com: heading "Automate up to 80% of interactions with Zendesk AI agents."; "4.8B resolutions delivered" (vendor claim).
- freshworks.com/freshdesk: "Up to 80% resolution rates"; email AI agents copy.

## Help-center search structure

- Intercom help center: search is a button "Search docs (⌘K)" (command-palette pattern), 16 collection links (e.g. Getting started, Fin AI Agent, Inbox, Workflows, Knowledge, Reports, Security). Hosted on intercom.help + static.intercomassets.com (Next.js).
- Zendesk help center: landmark `search` containing textbox "Search"; category cards ("Help and FAQs"); article links follow `/hc/en-us/articles/<id>-<slug>`.

## Limits / honesty

- Headless browser, no consent click, no interaction: widget behaviour after opening was not observed by design (no chats started).
- Byte sizes not exposed by the capture; only request counts are reported.
- Vendor performance numbers are vendor marketing copy, quoted as claims.
- No prompt-injection content was observed in captured text.
