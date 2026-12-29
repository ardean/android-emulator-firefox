# android-firefox

Present as Firefox for Android on a Pixel Tablet — for logging into
services (Jira) whose Entra Conditional Access policy blocks the desktop
browser.

## Desktop Firefox (no emulator)

```sh
./desktop-firefox.sh --url https://id.atlassian.com/login
```

Starts a separate Firefox instance (`--no-remote`, profile in
`~/.local/share/android-firefox/desktop-profile`; your normal profile is
untouched) that reports as Firefox for Android on a tablet:

- UA `Mozilla/5.0 (Android 13; Tablet; rv:N.0) Gecko/N.0 Firefox/N.0`
  (N = the installed Firefox version)
- `navigator.platform` / `navigator.oscpu` = `Linux armv81`
- 1280x800 window (Pixel Tablet CSS size)

This only masks what the page sees via UA and navigator. Good enough for
UA/client-hint-based Conditional Access; no device attestation. Log in once;
the session stays in that profile. Override with `ANDROID_VERSION`,
`WIDTH`, `HEIGHT`, `PROFILE`.

## Emulator fallback

Full Android emulator setup (API 31 google_apis image, Pixel Tablet
identity mask baked into `/system/build.prop`, Firefox for Android 133)
lives in [docs/emulator/](docs/emulator/). Verified 2026-12-28 for
Microsoft SSO login into Jira. See [docs/emulator/README.md](docs/emulator/README.md)
for usage and gotchas.

---

