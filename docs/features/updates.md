# In-app updates and channels

The app updates itself from GitHub releases of `STmihan/sshift`. Each release carries a signed APK built by `.github/workflows/release.yml`.

## Channels

Settings → "Update channel" has two values (`UpdateChannel`):

| Channel  | GitHub endpoint                | What is offered                                      |
|----------|--------------------------------|------------------------------------------------------|
| `stable` | `GET /releases/latest`         | The latest stable release only                       |
| `dev`    | `GET /releases?per_page=30`    | The newest version among stable and dev releases     |

The channel is stored in the `settings` table under the `updateChannel` key. A missing or unknown value is read as `stable`, so users who updated from a build without channels stay on stable.

Switching the channel clears the cached update and immediately runs a check against the new channel, so an update from the old channel is never offered after the switch.

## Publishing

| Tag             | GitHub release            | Who receives it         |
|-----------------|---------------------------|-------------------------|
| `v1.0.7`        | regular, marked latest    | everyone                |
| `v1.0.7-dev.1`  | pre-release, not latest   | only the `dev` channel  |

The workflow treats any tag containing `-` as a pre-release (`prerelease: true`, `make_latest: false`).

## Why old app versions are not affected

- Builds released before channels existed call `GET /releases/latest`. GitHub never returns pre-releases or drafts from that endpoint, so dev builds are invisible to them.
- The stable flow, the cached update format and the skipped-version key are unchanged.

## Versions

- Versions are compared with semver (`pub_semver`): `1.0.6 < 1.0.7-dev.1 < 1.0.7-dev.2 < 1.0.7 < 1.0.8-dev.1`.
- A dev user is offered the stable `1.0.7` on top of `1.0.7-dev.N`.
- A user who switches from `dev` back to `stable` while on `1.0.8-dev.1` gets no update until a stable version above it (`1.0.8`) is released. Nothing is downgraded.
- The Android `versionCode` is the workflow run number. Dev and stable builds come from the same workflow, so it always grows and an APK of either channel installs over the other.
- On Android the `-dev.N` suffix is kept in `versionName`, which is what `PackageInfo.version` reports to the update check.
