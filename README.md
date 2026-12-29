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

## Reuse the session from jira-working-hours

Start with a debug port and point the Go server at it:

```sh
DEBUG_PORT=28082 ./desktop-firefox.sh --url https://qualitasag.atlassian.net/jira
```

Then in `jira-working-hours/.env`:

```
JIRA_CDP_URL=http://127.0.0.1:28082
```

The server talks to Firefox' native WebDriver BiDi remote agent over
WebSocket (no geckodriver needed) and reuses the logged-in session for
ticket sync and worklog posts — same as the Brave/CDP flow, just Firefox.
Only one client can hold the BiDi session at a time; close the UI tab
usage or restart Firefox if a run reports "Maximum number of active
sessions".

## Verified

2026-12-29: logged into Atlassian Jira (`id.atlassian.com` / Entra SSO)
successfully with this profile on a Linux desktop — the Entra Conditional
Access policy blocking the regular desktop browser accepts this spoof.

## Limitations

- **No device attestation.** Only UA / `navigator` / client hints are
  masked. Checks that inspect TLS fingerprint, HTTP/2 fingerprint, or
  Play Integrity would still see a desktop.
- **Gecko version is the real one.** Android Firefox reports its own
  version, so a site checking "Firefox for Android ≤ X" sees the desktop's
  newer version number.
- **Session lives in the dedicated profile.** The Jira login cookie is in
  `~/.local/share/android-firefox/desktop-profile`. Clearing that profile
  logs you out; the normal browser profile is never touched.
- **Touch:** `dom.w3c_touch_events.enabled=1` is set, but a headless probe
  on Firefox 162 still reported no touch points. Sites gating purely on
  touch would notice.

## Troubleshooting

- If a site still blocks, first compare what it sees with
  `about:preferences`-independent probes (e.g. open the site and run
  `navigator.userAgent`, `navigator.platform` in the DevTools console).
  If UA shows Android but the block persists, it is fingerprint/attestation
  based, not UA based.
- Re-generate `user.js` after changing `ANDROID_VERSION` by re-running the
  script — it rewrites the file each start.
- Another PC: copy the repo (or just `desktop-firefox.sh`), run it, log in.
  No emulator or SDK needed anywhere.
