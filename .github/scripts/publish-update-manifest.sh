#!/usr/bin/env bash
set -euo pipefail

readonly branch="updates"
readonly push_attempts=3

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <release-tag>" >&2
  exit 2
fi

tag="$1"
release="$(gh release view "$tag" --json tagName,body,url,isPrerelease,assets)"
channel="$(jq -r 'if .isPrerelease then "dev" else "stable" end' <<<"$release")"
manifest="$(jq '
  (.assets | map(select(.name | endswith(".apk"))) | first) as $apk
  | if $apk == null then error("release \(.tagName) has no APK asset") else . end
  | {
      version: (.tagName | ltrimstr("v")),
      notes: .body,
      apkUrl: $apk.url,
      apkSize: $apk.size,
      releaseUrl: .url
    }
' <<<"$release")"

worktree="$(mktemp -d)"
trap 'git worktree remove --force "$worktree" >/dev/null 2>&1 || true' EXIT

if git fetch --quiet --depth 1 origin "$branch" 2>/dev/null; then
  git worktree add --quiet --detach "$worktree" FETCH_HEAD
else
  git worktree add --quiet --detach "$worktree"
  git -C "$worktree" checkout --quiet --orphan "$branch"
  git -C "$worktree" rm -r --quiet --force .
fi

printf '%s\n' "$manifest" >"$worktree/$channel.json"
git -C "$worktree" add "$channel.json"

if git -C "$worktree" diff --cached --quiet; then
  echo "$channel.json already points to $tag"
  exit 0
fi

git -C "$worktree" commit --quiet -m "Publish $tag to $channel channel"

for attempt in $(seq "$push_attempts"); do
  if git -C "$worktree" push --quiet origin "HEAD:refs/heads/$branch"; then
    echo "Published $tag to $channel.json"
    exit 0
  fi

  echo "Push attempt $attempt failed, rebasing on the latest $branch" >&2
  git -C "$worktree" fetch --quiet origin "$branch"
  git -C "$worktree" rebase --quiet FETCH_HEAD
done

echo "Failed to publish $channel.json after $push_attempts attempts" >&2
exit 1
