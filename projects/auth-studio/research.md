# Auth Studio: REA teardown evidence log

Date: 2026-10-25. Tool: REA `capture_browser_scenario`, Brave (headless, launch mode), 1280x720, empty profile.
Captured: network + frame events, final URL, DOM and accessibility tree. Public pages only. No sign-in, no account creation, nothing typed.
Counts below are for ONE page load (each run loaded the start URL, then the scripted step; the duplicate initial load is excluded).

## Captures
| # | URL (public) | Actions | Result |
|---|---|---|---|
| C1 | https://dashboard.clerk.com/sign-up (Clerk's own sign-up, built on Clerk components) | goto, wait 6s | OK, 145 requests |
| C2 | https://manage.auth0.com/ (redirects to Auth0 Universal Login) | goto, wait 7s | OK, 10 requests |
| C3 | https://manage.auth0.com/ then click link "Sign up" | wait 5s, click, wait 6s | OK, 16 requests, landed on /u/signup/identifier |
| C4 | https://fir-ui-demo-84a6c.firebaseapp.com/ (public FirebaseUI demo) | goto, wait 6s | OK, 24 requests |

## C1 Clerk sign-up (dashboard.clerk.com)
- 145 requests, 11 hosts (protect subdomains grouped), 106 scripts, 18 fetch, 12 requests failed (likely Brave shields blocking telemetry; not verified).
- Requests by host: dashboard.clerk.com 107 (app), *.client.protect.clerk.com 10, clerk.clerk.com 8, o449981.ingest.us.sentry.io 5, js.stripe.com 3, inline/blob 3, cdn.protect.clerk.com 2, clerk-telemetry.com 2, img.clerk.com 2, m.stripe.network 2, m.stripe.com 1.
- SDK scripts from clerk.clerk.com (Frontend API host): @clerk/clerk-js@6 (clerk.browser.js, resolved to 6.40.1) and @clerk/ui@1 (ui.browser.js, resolved to 1.41.2).
- Bot protection: a loader.js served from a per-instance *.client.protect.clerk.com host plus cdn.protect.clerk.com. No Cloudflare Turnstile / reCAPTCHA / hCaptcha host contacted.
- Frames: 2 Stripe iframes (js.stripe.com m-outer, m.stripe.network inner). Stripe.js loads on the sign-up page.
- Sign-up UI (accessibility tree): heading "Create your account"; buttons GitHub, Google; "or"; Email address + Password (one screen); Continue. 2 social + 2 fields, 1 screen visible.
- Passkey signals on sign-up DOM: none (no "passkey" string, no autocomplete="webauthn"). autocomplete="new-password" present.

## C2/C3 Auth0 Universal Login (auth0.auth0.com)
- Redirect chain: manage.auth0.com/ -> manage.auth0.com/login -> auth0.auth0.com/authorize (OIDC, scope openid profile email) -> auth0.auth0.com/u/login/identifier. 3 document redirects.
- C2: 10 requests, 3 hosts (cdn.auth0.com 6, manage.auth0.com 2, auth0.auth0.com 2), 1 script. Page is server-rendered.
- C3 after clicking Sign up: 16 requests, 3 hosts (cdn.auth0.com 11, auth0.auth0.com 3, manage.auth0.com 2), 2 scripts. Script: cdn.auth0.com/ulp/react-components/.../libphonenumber-js-bundle.js.
- Login and sign-up are identifier-first: Email address + Continue only. 4 social buttons: LinkedIn, Microsoft Account, GitHub, Google (hidden connection values github, google-oauth2, linkedin, windowslive).
- Passkey signals: hidden fields webauthn-available and webauthn-platform-available (the page probes the device before submit); markup and script reference "signup-with-passkeys", "allow-passkeys", "passkey-begin-button". Also an is-brave probe.
- Bot protection: captcha code paths reference Cloudflare Turnstile (challenges.cloudflare.com) and Arkose; no captcha host was contacted on these loads. autocomplete="email" on the identifier field.
- No iframes on the login page (single top frame).

## C4 FirebaseUI demo (Firebase Auth + Google sign-in)
- 24 requests, 5 hosts: www.gstatic.com 11, fir-ui-demo-84a6c.firebaseapp.com 8, accounts.google.com 3, fonts.googleapis.com 1, fonts.gstatic.com 1. 7 scripts. 0 redirects.
- SDK scripts: www.gstatic.com/firebasejs/9.13.0/firebase-app-compat.js and firebase-auth-compat.js; firebaseui.js (self-hosted dist); accounts.google.com/gsi/client (Google Identity Services).
- 9 sign-in options listed: Google, Facebook, Twitter, GitHub, email, phone, Microsoft, Apple, Continue as guest (anonymous).
- Demo config shows reCAPTCHA (normal or invisible) for phone auth and email method Password vs Email Link (Email Link checked by default). "Sign In with Redirect" and "Sign In with Popup" modes.
- Passkey signals: none.

## Key numbers used on the page
- Requests per load: Clerk 145, Auth0 login 10 / sign-up 16, FirebaseUI 24.
- Hosts per load: Clerk 11, Auth0 3, FirebaseUI 5.
- Social providers visible: Clerk 2, Auth0 4, FirebaseUI 8 (+ guest).
- Passkey signals: Auth0 yes (capability probes + passkey sign-up code), Clerk sign-up no, FirebaseUI no.

## Findings
1. Two integration patterns: Clerk renders auth UI inside the app's own page from an SDK on a Frontend API host (embedded components); Auth0 redirects to a vendor-hosted page via OIDC /authorize (hosted login). Firebase sits between: SDK in page, provider popup or redirect.
2. Hosted login is light: Auth0 login page used 10 requests and 1 script vs 145 requests / 106 scripts on Clerk's app sign-up page (the latter includes the full dashboard app bundle, so not a pure SDK cost).
3. Auth0 asks for one field first (identifier-first) and probes WebAuthn platform support before submit, which lets it offer passkeys to capable devices only.
4. Bot defence differs: Clerk ships its own protect loader on a per-instance subdomain; Auth0 has Turnstile/Arkose code paths that load on demand; FirebaseUI uses reCAPTCHA for phone OTP.
5. Third parties ride along: Sentry and Stripe load on Clerk's sign-up page; Google Fonts and GSI on the Firebase demo.

## Limitations
- Headless Brave with shields; 12 Clerk requests failed. Counts are one load, one region, one date.
- Auth0 captcha behaviour is inferred from markup only; no challenge was triggered.
- No content in captured pages attempted to instruct the agent.
