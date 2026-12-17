#!/usr/bin/env bash
# Moves a chart to the newest stable release of its app: sets appVersion, the app image
# in artifacthub.io/images, a new artifacthub.io/changes list, and bumps the chart version
# by the same semver level as the app (patch, minor or major).
#
# Pre-releases (e.g. 2.0.0-alpha.1) and drafts are never picked: the GitHub "latest release"
# endpoint skips them, and only plain X.Y.Z tags are accepted.
#
# Usage: bump-app-version.sh <chart-dir> <app-owner/repo> [<version>]
#   <version>  use this X.Y.Z instead of the latest release (it must still be newer)
#
# Prints key=value lines (changed, version, previous, chart_version, level, release_url) for
# the workflow. Needs mikefarah/yq v4, and `gh` unless <version> is given.
set -euo pipefail

chart_dir="${1:?usage: bump-app-version.sh <chart-dir> <app-owner/repo> [<version>]}"
app_repo="${2:?usage: bump-app-version.sh <chart-dir> <app-owner/repo> [<version>]}"
requested="${3:-}"
chart_yaml="$chart_dir/Chart.yaml"

semver='^[0-9]+\.[0-9]+\.[0-9]+$'

if [[ -n "$requested" ]]; then
  tag="v${requested#v}"
else
  tag=$(gh api "repos/$app_repo/releases/latest" --jq '.tag_name')
fi
latest="${tag#v}"
if [[ ! "$latest" =~ $semver ]]; then
  echo "::error::$app_repo release $tag is not a stable X.Y.Z version" >&2
  exit 1
fi

current=$(yq '.appVersion' "$chart_yaml")
chart_version=$(yq '.version' "$chart_yaml")
if [[ ! "$current" =~ $semver || ! "$chart_version" =~ $semver ]]; then
  echo "::error file=$chart_yaml::appVersion ($current) and version ($chart_version) must be X.Y.Z" >&2
  exit 1
fi

if [[ "$latest" == "$current" ]] ||
  [[ "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -n1)" != "$latest" ]]; then
  echo "$chart_dir: appVersion $current is up to date with $app_repo $tag" >&2
  echo "changed=false"
  exit 0
fi

IFS=. read -r a_major a_minor _ <<<"$current"
IFS=. read -r b_major b_minor _ <<<"$latest"
IFS=. read -r c_major c_minor c_patch <<<"$chart_version"
if ((b_major != a_major)); then
  level="major"
  new_chart_version="$((c_major + 1)).0.0"
elif ((b_minor != a_minor)); then
  level="minor"
  new_chart_version="$c_major.$((c_minor + 1)).0"
else
  level="patch"
  new_chart_version="$c_major.$c_minor.$((c_patch + 1))"
fi

release_url="https://github.com/$app_repo/releases/tag/$tag"
app_name="${app_repo#*/}"

# Edit the text rather than round-tripping through yq, which would reformat the file.
tmp=$(mktemp)
awk -v app="$latest" -v chart="$new_chart_version" -v old="$current" \
  -v name="$app_name" -v url="$release_url" '
  # Inside the artifacthub.io/changes block: drop the old entries.
  in_changes && /^    / { next }
  in_changes { in_changes = 0 }
  /^version:/ { print "version: " chart; next }
  /^appVersion:/ { print "appVersion: " app; next }
  /^  artifacthub\.io\/changes:/ {
    print "  artifacthub.io/changes: |"
    print "    - kind: changed"
    print "      description: \"Update " name " to " app " (release notes: " url ")\""
    in_changes = 1
    next
  }
  # The app image in artifacthub.io/images, pinned to the old appVersion.
  index($0, "/" name ":" old) { sub("/" name ":" old "$", "/" name ":" app) }
  { print }
' "$chart_yaml" >"$tmp"
cat "$tmp" >"$chart_yaml"
rm -f "$tmp"

# Fail loudly if the file did not come out as intended.
[[ "$(yq '.appVersion' "$chart_yaml")" == "$latest" ]]
[[ "$(yq '.version' "$chart_yaml")" == "$new_chart_version" ]]
yq -e '.annotations["artifacthub.io/changes"] | from_yaml | .[0].kind == "changed"' "$chart_yaml" >/dev/null

echo "$chart_dir: appVersion $current -> $latest, chart $chart_version -> $new_chart_version ($level)" >&2
cat <<OUT
changed=true
version=$latest
previous=$current
chart_version=$new_chart_version
level=$level
release_url=$release_url
OUT
