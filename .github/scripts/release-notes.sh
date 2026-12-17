#!/usr/bin/env bash
# Prints Markdown release notes for one chart, built from the artifacthub.io/changes
# annotation in its Chart.yaml, the app version, the commits since the chart's previous
# release tag, and a diff link.
#
# Usage: release-notes.sh <chart-dir> [<repository>]
# Needs git history with tags (fetch-depth: 0) and mikefarah/yq v4.
set -euo pipefail

chart_dir="${1:?usage: release-notes.sh <chart-dir> [<owner/repo>]}"
repo="${2:-${GITHUB_REPOSITORY:-estahn/charts}}"
chart_yaml="$chart_dir/Chart.yaml"

name=$(yq '.name' "$chart_yaml")
version=$(yq '.version' "$chart_yaml")
app_version=$(yq '.appVersion // ""' "$chart_yaml")
tag="$name-$version"

# Previous release of this chart: the highest existing tag below this version.
previous=$({ git tag -l "$name-[0-9]*"; echo "$tag"; } | sort -uV |
  grep -B1 -x "$tag" | grep -vx "$tag" || true)

changes=$(yq '.annotations["artifacthub.io/changes"] // ""' "$chart_yaml")

if [[ -n "$app_version" ]]; then
  echo "App version: **$app_version**"
  echo
fi

if [[ -n "$changes" ]]; then
  # Entries are either {kind, description} maps or plain strings (older charts).
  declare -A titles=(
    [security]="Security" [added]="Added" [changed]="Changed"
    [fixed]="Fixed" [deprecated]="Deprecated" [removed]="Removed"
  )
  for kind in security added changed fixed deprecated removed; do
    items=$(printf '%s\n' "$changes" | yq ".[] | select(kind == \"map\" and .kind == \"$kind\") | .description")
    if [[ -n "$items" ]]; then
      echo "### ${titles[$kind]}"
      printf '%s\n' "$items" | sed 's/^/- /'
      echo
    fi
  done
  plain=$(printf '%s\n' "$changes" | yq '.[] | select(kind == "scalar")')
  if [[ -n "$plain" ]]; then
    echo "### Changes"
    printf '%s\n' "$plain" | sed 's/^/- /'
    echo
  fi
else
  yq '.description' "$chart_yaml"
  echo
fi

if [[ -n "$previous" ]]; then
  commits=$(git log --no-merges --format='%s' "$previous..HEAD" -- "$chart_dir" |
    grep -v '^docs: update helm-docs$' || true)
  if [[ -n "$commits" ]]; then
    echo "### Pull requests"
    # GitHub links "#123" in release notes to the pull request.
    printf '%s\n' "$commits" | sed 's/^/- /'
    echo
  fi
  echo "**Full diff**: https://github.com/$repo/compare/$previous...$tag"
  echo
fi

repo_owner="${repo%%/*}"
repo_name="${repo#*/}"
cat <<NOTES
\`\`\`sh
helm repo add $repo_owner https://$repo_owner.github.io/$repo_name/
helm upgrade --install $name $repo_owner/$name --version $version
\`\`\`
NOTES
