# In-app updates and channels

The app updates itself from GitHub releases of `STmihan/sshift`. Each release carries a signed APK built by `.github/workflows/release.yml`.

## Channels

Settings → "Update channel" has two values (`UpdateChannel`):

| Channel  | Manifests read                 | What is offered                                  |
|----------|--------------------------------|--------------------------------------------------|
| `stable` | `stable.json`                  | The latest stable release                        |
| `dev`    | `stable.json` and `dev.json`   | The newest version among stable and dev releases |

The channel is stored in the `settings` table under the `updateChannel` key. A missing or unknown value is read as `stable`, so users who updated from a build without channels stay on stable.

Switching the channel clears the cached update and immediately runs a check against the new channel, so an update from the old channel is never offered after the switch.

## Where the app looks for updates

1. **Update manifests** (primary). Small JSON files on the `updates` branch of the repository, read from `https://raw.githubusercontent.com/STmihan/sshift/updates/<channel>.json`. raw.githubusercontent.com does not have the GitHub API limit of 60 unauthenticated requests per hour per IP, which users behind a VPN or a mobile carrier NAT hit regularly (the API then answers `403`). The CDN caches files for about 5 minutes, so a new release can take that long to show up.
2. **GitHub API** (fallback). If any manifest fails (network error, timeout of 10 s, non-200, malformed JSON), the app logs a warning and asks the GitHub API instead: `GET /releases/latest` for `stable`, `GET /releases?per_page=30` for `dev`.

The manifest format is the same as the cached update (`app_update_json_mapper.dart`):

```json
{
  "version": "1.0.7",
  "notes": "release body",
  "apkUrl": "https://github.com/STmihan/sshift/releases/download/v1.0.7/sshift-1.0.7.apk",
  "apkSize": 67995689,
  "releaseUrl": "https://github.com/STmihan/sshift/releases/tag/v1.0.7"
}
```

Each tag build runs `.github/scripts/publish-update-manifest.sh <tag>` after creating the release. It writes `dev.json` for pre-releases and `stable.json` for regular releases and pushes the `updates` branch (creating it as an orphan branch if it does not exist). It can also be run by hand with `gh` logged in, for example to republish a release.

## Rate limit errors

When the GitHub API answers `403` or `429`, the repository throws `UpdatesRateLimitedException` with the reset time from `x-ratelimit-reset` (or `retry-after`) and an excerpt of the response body for the logs. The settings screen shows "GitHub is temporarily limiting update checks. Try again after HH:MM or turn off your VPN" instead of the generic error.

## Publishing

| Tag             | GitHub release            | Who receives it         |
|-----------------|---------------------------|-------------------------|
| `v1.0.7`        | regular, marked latest    | everyone                |
| `v1.0.7-dev.1`  | pre-release, not latest   | only the `dev` channel  |

The workflow treats any tag containing `-` as a pre-release (`prerelease: true`, `make_latest: false`).

## Why old app versions are not affected

- Builds released before channels existed call `GET /releases/latest`. GitHub never returns pre-releases or drafts from that endpoint, so dev builds are invisible to them.
- Builds released before the manifests existed keep using the GitHub API, so they are subject to its rate limit until they update.
- The stable flow, the cached update format and the skipped-version key are unchanged.

## Versions

- Versions are compared with semver (`pub_semver`): `1.0.6 < 1.0.7-dev.1 < 1.0.7-dev.2 < 1.0.7 < 1.0.8-dev.1`.
- A dev user is offered the stable `1.0.7` on top of `1.0.7-dev.N`.
- A user who switches from `dev` back to `stable` while on `1.0.8-dev.1` gets no update until a stable version above it (`1.0.8`) is released. Nothing is downgraded.
- The next stable build may have an older database schema than the dev build. It still opens the database, see
  `docs/features/database.md`.
- The Android `versionCode` is the workflow run number. Dev and stable builds come from the same workflow, so it always grows and an APK of either channel installs over the other.
- On Android the `-dev.N` suffix is kept in `versionName`, which is what `PackageInfo.version` reports to the update check.
