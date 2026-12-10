# OTP Router: REA evidence log

Date: 2026-10-25. Tool: REA `capture_browser_scenario`, Brave (headless, launch mode), 1280x720, empty storage.
Each capture: `goto` start URL, then `wait_for_timeout` 6000 ms. Events: network. At end: url, dom.
No clicks, no form input, no OTP triggered, no phone number or email entered. Public pages only.

## Captures

| # | URL | Final URL | Duration | Evidence id (prefix) |
|---|-----|-----------|----------|----------------------|
| 1 | https://www.twilio.com/en-us/user-authentication-identity/verify | same | 8.2 s | ev_b9c365dabddf5ff15 |
| 2 | https://msg91.com/in/otp | same | 9.1 s | ev_46c59c5aa3537100f |
| 3 | https://www.plivo.com/verify/ | same | 9.8 s | ev_0f1dd525104740341 |
| 4 | https://www.flipkart.com/account/login | https://www.flipkart.com/login (302 then 301 then 200) | 7.8 s | ev_16239c2a2de340945 |

All four completed (completeness: complete). No capture was blocked.

## Requests by party (request events with a hostname)

| Page | Requests | First party | Third party | Distinct 3P hosts | Failed |
|------|---------:|------------:|------------:|------------------:|-------:|
| Twilio Verify | 171 | 87 | 84 | 27 | 12 |
| MSG91 OTP | 163 | 90 | 73 | 22 | 20 |
| Plivo Verify | 120 | 64 | 56 | 30 | 7 |
| Flipkart login | 61 | 54 | 7 | 2 | 1 |

First party = vendor's own domains (twilio.com; msg91.com + phone91.com; plivo.com; flipkart.com + flixcart.com).
Twilio had 3 extra non-HTTP (data:) requests excluded.

## Top hosts

- Twilio: www.twilio.com 87, consent.trustarc.com 18, cdn.segment.com 7, px.ads.linkedin.com 7, dev.visualwebsiteoptimizer.com 6, obseu.powerrobotflower.com 5, www.googletagmanager.com 4, jscloud.net 4, assets.adobedtm.com 3, bat.bing.com 3. Script types: 96 of 174 requests were scripts.
- MSG91: msg91.com 49, blacksea.msg91.com 35 (embedded chatbot iframe), www.google.com 18 (ads/conversion collect), googleads.g.doubleclick.net 8, www.google.co.in 8, api.phone91.com 6 (chat widget backend), connect.facebook.net 5.
- Plivo: www.plivo.com 58, www.google.com 10 (ads collect), f.plivo.com 6, HubSpot family (js.hs-scripts.com, js.hs-analytics.net, js.hs-banner.com, js.hubspot.com, api.hubapi.com, track.hubspot.com, perf-na1.hsforms.com) 7, ipapi.co 1 (geo-IP lookup).
- Flipkart login: static-assets-web.flixcart.com 37, 2.rome.api.flipkart.com 9 (POST fetch), bam.nr-data.net 6, sonic/1.sonic.fdp.api.flipkart.com 3, www.flipkart.com 3, ac.flixcart.com 2, js-agent.newrelic.com 1.

## Third-party script vendors seen (host + public filename only)

- Twilio: Adobe Launch (assets.adobedtm.com), Segment analytics.js + analytics-next bundles, TrustArc consent (notice.js), Google Tag Manager/gtag, Meta fbevents.js, LinkedIn insight.min.js, Bing bat.js, 6sense (j.6sc.co), Yahoo Japan ytag.js, VWO, Adobe RUM (rum.hlx.page), a script from euob.powerrobotflower.com (vendor not identified; not verified as anti-bot).
- MSG91: GTM/gtag, Meta fbevents.js, Microsoft Clarity (2 tags), LinkedIn insight, X/Twitter uwt.js, G2 attribution, Cloudflare Insights beacon, Netlify RUM, Cobrowse.io (CobrowseIO.js).
- Plivo: GTM, Google analytics.js, HubSpot (scripts, analytics, banner, ads pixel, web interactives), Bing bat.js, Quora qevents.js, LinkedIn insight, G2 attribution, Clarity.
- Flipkart login: New Relic browser agent (nr-spa-1.317.0.min.js) is the only third-party script. No OTP vendor SDK, no CAPTCHA script loaded on the phone-entry step.

## Fraud / bot protection hosts

- No reCAPTCHA, hCaptcha, Turnstile or Arkose request on any of the 4 pages (searched request URLs for captcha/recaptcha/turnstile/arkose).
- Fraud controls appear only as marketed product features (page copy), not as client-side scripts:
  - Twilio page copy: "Fraud Guard" mentioned 6 times; "fraud" 23 times; "SMS pumping" 3; claims of protection against SMS pumping fraud and a cumulative customer-savings figure (vendor claim, not verified).
  - Plivo page copy: "Fraud Shield" with an illustrated list of numbers marked "high risk", "$0 cost leakage to SMS pumping", and "only pay for channel" (no per-verification fee) messaging (vendor claim).
  - MSG91 page copy: "fraud prevention" by monitoring and blocking suspicious IP addresses; background/silent verification messaging.

## OTP input UX in the DOM

- Flipkart login (only page with a real auth input): phone-first. Copy "Enter your phone number to continue", fixed "+91" prefix, one `<input type="number">`, no `autocomplete`, no `inputmode`. "Use Email-ID" offered as an alternative. OTP boxes are not on the first step (not reached; we did not submit).
- Twilio, MSG91, Plivo marketing pages: 0 OTP inputs. `autocomplete="one-time-code"` count 0 and `inputmode="numeric"` count 0 on all four pages. Vendor pages show OTP UX as images/illustrations, not live widgets.
- Iframes: Twilio 1 (GTM), MSG91 2 (blacksea.msg91.com chatbot), Plivo 1 (GTM), Flipkart 0.

## Channels advertised (keyword counts in visible page text)

| Page | SMS | WhatsApp | Voice | Email | RCS | Other |
|------|----:|---------:|------:|------:|----:|-------|
| Twilio | 30 | 8 | 12 | 11 | 3 | Silent Network Auth 3, TOTP 2, push 4, passkey 1 |
| MSG91 | 9 | 8 | 6 | 8 | 2 | push 2, magic link 3 |
| Plivo | 28 | 8 | 12 | 2 | 3 | "RCS & email coming soon" |

## Findings used on the page

1. F1: Vendor marketing pages are tracker-heavy: 56 to 84 third-party requests across 22 to 30 hosts. The consumer login page that actually collects a phone number loads 7 third-party requests from 2 hosts (New Relic only).
2. F2: No client-side CAPTCHA or bot script on any page. SMS pumping defence is sold as a server-side feature (Twilio Fraud Guard, Plivo Fraud Shield, MSG91 IP blocking).
3. F3: WhatsApp is now advertised as a first-class OTP channel by all three vendors (8 mentions each), next to SMS and voice.
4. F4: The phone-first login (Flipkart) uses a single `type="number"` field with a fixed +91 prefix and no autocomplete hints; OTP send happens server-side via first-party POST APIs (rome.api.flipkart.com), so no OTP vendor is visible from the browser.
5. F5: Plivo pitches "no per-verification fee, pay channel cost only"; Twilio and MSG91 pages lead with channel breadth. Pricing is not reproduced here; any cost numbers in the prototype are editable sample assumptions.

## Untrusted content

No instructions to run, install or send anything were found in captured content. Nothing was followed.
