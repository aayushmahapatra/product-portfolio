# Event Inspector: REA evidence log

Date: 2026-10-25. Tool: REA `capture_browser_scenario` (Playwright, Brave/Chromium 155, headless, launch mode).
Scenario per site: goto home page, wait 8 s, capture `network` events. No clicks, no consent given, no sign-in.
Environment: 1280x720, locale en-US, timezone UTC, empty storage, service workers blocked.
Note: the capture machine's IP is in India. stripe.com redirected to stripe.com/in and notion.com contacted www.google.co.in, so results reflect an Indian fresh visitor who has not consented. Banners were left as shown. Pages that gate trackers behind consent will undercount.

## Method
- Counted `request` events per origin. "Outside hosts" = origins not on the site's own registrable domain(s) (some are the company's own CDN, noted).
- Matched URLs against a vendor list: GA4, GTM, Google Ads/DoubleClick, Segment, RudderStack, Amplitude, Mixpanel, PostHog, Heap, Statsig, LaunchDarkly, Optimizely, VWO, Hotjar, FullStory, Microsoft Clarity, Datadog RUM, Sentry, New Relic, Meta pixel, LinkedIn Insight, X pixel, Bing UET, Reddit, TikTok, Marketo, HubSpot, OneTrust, Transcend, Cookiebot, CleverTap, MoEngage, WebEngage and others.
- "Tracking requests" = vendor-matched requests (excluding consent tools) + first-party collector hosts identified by name.
- Only hosts and counts recorded. No paths with IDs, payloads, cookies or code.

## Captures

| Site | Final URL | Requests | Hosts | Outside hosts | Outside reqs | Tracking reqs | Failed |
|---|---|---|---|---|---|---|---|
| notion.com | www.notion.com/ | 239 | 37 | 34 | 141 | 75 | 19 |
| linear.app | linear.app/ | 416 | 7 | 1 | 1 | 3 | 0 |
| vercel.com | vercel.com/ | 105 | 4 | 3 | 4 | 2 | 2 |
| stripe.com | stripe.com/in | 117 | 6 | 2 | 5 | 8 | 3 |
| duolingo.com | www.duolingo.com/ | 122 | 10 | 8 | 107 | 1 | 0 |
| flipkart.com | www.flipkart.com/ | 97 | 8 | 2 | 7 | 12 | 15 |

Blocked (honest failures, headless bot protection):
- swiggy.com: HTTP 403 from CloudFront on the document. No page loaded.
- zepto.com: HTTP 202 with AWS WAF challenge script, then 429 on reload. No page loaded.
- zomato.com: net::ERR_HTTP2_PROTOCOL_ERROR on the document.
- flipkart.com used as the Indian substitute.

## Vendors seen per site (request counts)

- notion.com: Google Ads/DoubleClick 37, Google Tag Manager 10, LinkedIn Insight 7, Bing UET 4, X/Twitter pixel 3, Marketo 3, Meta pixel 2, GA4 (analytics.google.com) 2, Microsoft Clarity 1, Sentry 1, Vercel Speed Insights script (first-party path) 1. Consent: Transcend (4). Also Splunk Cloud HTTP inputs host (4 POST, log/telemetry), plus Naver, metadata.io, Tailor, pdscrb.com and trkn.us hosts (ad/ABM, not on vendor list). Contentful image CDN 46.
- linear.app: Sentry 1. First-party hosts: static, api, constellation, webassets and e.linear.app (2 requests, one POST; looks like a first-party event/flag endpoint). 382 of 416 requests are static.linear.app assets.
- vercel.com: Sentry 2. Two vercel-storage blob hosts (Vercel's own storage). No GA/GTM seen.
- stripe.com: Google Tag Manager 2. First-party r.stripe.com 3 and q.stripe.com 3 (telemetry-style subdomains). 98 of 117 requests are b.stripecdn.com assets.
- duolingo.com: OneTrust consent 6 (cdn.cookielaw.org, geolocation.onetrust.com), Google Tag Manager 1, reCAPTCHA 3, Google accounts 2. No GA hits fired. 89 requests to a CloudFront asset CDN.
- flipkart.com: New Relic browser agent 7 (js-agent.newrelic.com + bam.nr-data.net). First-party collector hosts sonic.fdp.api.flipkart.com / 1.sonic.fdp.api.flipkart.com: 5 POST.

## Key numbers
- Product-analytics / experimentation / replay vendors on list (Segment, Amplitude, Mixpanel, PostHog, Heap, Statsig, LaunchDarkly, Optimizely, Hotjar, FullStory): 0 of 6 sites on a logged-out home page load. Only replay-type tool seen: Microsoft Clarity on notion.com (1 request).
- Error/RUM monitoring is the most common third party: Sentry (notion, linear, vercel) and New Relic (flipkart) = 4 of 6 sites.
- Google Tag Manager: 3 of 6 (notion, stripe, duolingo).
- Outside hosts range 1 (linear) to 34 (notion). Tracking requests range 1 (duolingo) to 75 (notion).
- 4 of 6 sites send events to first-party-looking collector hosts (linear e., stripe r./q., flipkart fdp, notion via splunkcloud) instead of a visible vendor host.
- Consent: notion loaded Transcend and still fired 70+ ad and analytics requests with no interaction in this region. duolingo loaded OneTrust (with a geolocation lookup) and only the GTM loader fired; no analytics hits.

## Findings (used on the page)
1. Marketing pages and product analytics are different stacks. Ad pixels and tag managers show up on public pages; Segment/Amplitude/Mixpanel-class tools did not load on any of the 6 home pages. Product events likely live behind login or behind first-party endpoints. (Inference from absence; not proof.)
2. First-party collection is the norm at scale: 4 of 6 send telemetry to their own subdomains. This survives ad blockers and keeps the vendor choice swappable.
3. Error/RUM monitoring (Sentry, New Relic) is the most universal "analytics" vendor: 4 of 6.
4. Consent is geo-dependent and changes what you measure: the same kind of consent tool (Transcend vs OneTrust) produced 75 vs 1 tracking requests for this Indian visitor.
5. Engineering-led brands run lean: linear 1 outside host, vercel 3, stripe 2, vs notion 34.

## Untrusted content
No instructions were found in captured network metadata. Response bodies were not captured.
