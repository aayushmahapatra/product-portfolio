# Checkout Lab: REA evidence log

Date: 2026-10-25. Tool: REA `capture_browser_scenario`, Brave headless, 1280x720, empty storage, service workers blocked.
Actions limited to goto / wait / click on public UI. No card details, logins, accounts or form submissions.
Counts below are unique network requests (REA "request" events), not request+response+finished events.

## Captures

| # | URL | Actions | Requests | Hosts | Frames attached | Duration |
|---|-----|---------|---------:|------:|----------------:|---------:|
| C1 | https://checkout.stripe.dev/ | load (twice: start_url + goto), wait 6s | 90 | 3 | 0 | n/a |
| C2 | https://checkout.stripe.dev/ | load, wait 5s, click "View demo", wait 10s | 143 | 13 | 10 | 16.7s |
| C3 | https://razorpay.com/demo/ | load, wait 8s | 317 | 37 | 6 | 11.8s |
| C4 | https://razorpay.com/demo/ | load, wait 7s, click "Pay with Razorpay", wait 9s | 599 | 59 | 16 | 19.7s |
| C5 | https://developer.paypal.com/demo/checkout/ | load, wait 12s | 63 | 6 | 0 | 15.0s |

## C1/C2 Stripe (checkout.stripe.dev, "Full page" / embedded demo)
- Landing (C1) contacts only checkout.stripe.dev, Google Fonts (2 hosts); analytics is first-party (Vercel insights script served from the demo host). No js.stripe.com until the demo is opened.
- After "View demo" (C2), 71 requests in the post-click steps. By host (post-click): js.stripe.com 40, maps.googleapis.com 8, checkout.stripe.dev 6, api.stripe.com 3, m.stripe.com 3, b.stripecdn.com 3, merchant-ui-api.stripe.com 2, m.stripe.network 2, errors.stripe.com 2, img.stripecdn.com 1, checkout-cookies.stripe.com 1.
- Whole session C2 by host: js.stripe.com 40, fonts.gstatic.com 29, fonts.googleapis.com 25, checkout.stripe.dev 24, maps.googleapis.com 8, other Stripe hosts 17.
- 10 of 13 hosts are Stripe-owned (incl. the demo host). Non-Stripe: Google Fonts (2), Google Maps (loaded inside a Stripe frame on b.stripecdn.com for address autocomplete).
- Frames navigated to cross-origin Stripe documents: js.stripe.com embedded-checkout-inner, link-login-inner (Link), controller, m-outer, checkout-inner-address-autocomplete; m.stripe.network (fraud signals frame); b.stripecdn.com GoogleMaps frame. 7 vendor frames.
- Host page accessibility tree shows only "iframe" nodes where the checkout form sits: card fields are not in the merchant DOM.
- Demo controls on host page: one-time vs recurring payment, promotion codes, tax, shipping, phone, billing address, save payment details, terms, custom fields; button text "Pay / Book / Donate"; 10 country presets.
- Script names observed (public filenames): stripe.js v3 bundles incl. checkout-embedded-app-init, submit-wallet-button, phone-numbers-lib, sentry; m.stripe.network out-4.5.45.js.
- Frame URL carried a publishable test key (pk_test). Not reproduced.

## C3/C4 Razorpay (razorpay.com/demo/)
- Landing (C3): 317 requests, 37 hosts; Razorpay-owned 9 hosts; 28 non-Razorpay hosts, mostly marketing and analytics (Segment, Google Ads/Analytics/GTM, DoubleClick, LinkedIn, Facebook, AdRoll, Hotjar, HubSpot x9 hosts, Sentry, jsDelivr).
- checkout.razorpay.com/v1/checkout.js loads on landing, and an api.razorpay.com "checkout/public" frame is attached BEFORE the user clicks Pay (pre-warmed checkout iframe). checkout-static-next.razorpay.com served 130 requests on landing (chunked checkout assets incl. Apple Pay button chunks).
- Click "Pay with Razorpay" (C4): a fetch to the demo merchant's own backend (magicdevstore.kinsta.cloud, "create order") precedes the checkout opening: server-side order creation pattern.
- Post-click (steps 2-3): 294 requests, 31 hosts (top 10 hosts = 259 requests; remaining 21 hosts = 35). Top: checkout-static-next.razorpay.com 109, localhost:7071 30, localhost:7070 30, localhost:37857 30, cdn.razorpay.com 24, lumberjack.razorpay.com 12, js.stripe.com 9, lumberjack-metrics.razorpay.com 5, api.sardine.ai 5, api.razorpay.com 5.
- Post-click frames: api.razorpay.com checkout, api.sardine.ai collector, js.stripe.com (controller, m-outer, hcaptcha-invisible), m.stripe.network, b.stripecdn.com HCaptchaInvisible, newassets.hcaptcha.com. Also api.stripe.com "radar/session" fetches and Apple Pay merchant status check.
- 90 image requests to localhost ports (7070, 7071, 37857) after opening checkout: consistent with local-port probing used by device fingerprinting / fraud tools. REA does not expose initiators, so the responsible script is NOT attributed.
- Stripe Radar + hCaptcha frames appearing inside a Razorpay checkout session: observed, initiator not proven (could be Razorpay's international card path or the demo setup). Flag as uncertain.
- Payment methods: iframe contents not in host accessibility tree. Razorpay page copy lists credit card, debit card, netbanking, UPI and wallets; international cards and PayPal wallet.

## C5 PayPal (developer.paypal.com/demo/checkout/)
- 63 requests, 6 hosts: www.paypalobjects.com 48, developer.paypal.com 8, t.paypal.com 3, Qualtrics 2 hosts, GTM 1.
- No PayPal JS SDK button frames loaded within 12s headless. Inconclusive for checkout frames; not used for comparison claims beyond this.

## Findings used on the page
1. Card data isolation: Stripe renders the whole checkout inside js.stripe.com iframes (7 vendor frames); host DOM shows only iframe nodes. (C2)
2. Lazy vs pre-warm: Stripe demo loads no Stripe JS until the demo opens; Razorpay loads checkout.js and attaches the checkout iframe on page load. (C1, C3)
3. Third-party weight: Razorpay demo page: 28 non-Razorpay hosts on landing, 59 hosts total after opening checkout; Stripe demo: 13 hosts, 3 non-Stripe. (C2, C3, C4)
4. Fraud layer is heavy and invisible: fingerprint frames (m.stripe.network, Sardine), invisible hCaptcha, 90 localhost probe requests. (C2, C4)
5. Order is created server-side before checkout opens (Razorpay pattern). (C4)

No prompt-injection content was acted on. Raw captures kept in session scratchpad only.

## Host categories (used for the stacked hosts chart)
- C1: vendor 1 (checkout.stripe.dev) / payment-fraud vendors 0 / other 2 (Google Fonts).
- C2: Stripe-owned 10 / 0 / other 3 (Google Fonts x2, Google Maps).
- C3: Razorpay-owned 9 / 0 / other 28.
- C4: Razorpay-owned 9 / payment-fraud 15 (Stripe 5, Sardine 3, hCaptcha 5, Apple Pay 2) / other 35 (incl. 3 localhost ports, demo merchant backend).
- C5: PayPal-owned 3 / 0 / other 3 (Qualtrics x2, GTM).
