#!/usr/bin/env bash
# Prints Markdown release notes for one chart, built from the artifacthub.io/changes
# annotation in its Chart.yaml, the app version, the pull requests since the chart's
# previous release tag (looked up with `gh` when available), and a diff link.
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

changes_of() {
  yq '.annotations["artifacthub.io/changes"] // ""' "$1"
}
changes=$(changes_of "$chart_yaml")
# A list copied unchanged from the previous release describes that release, not this one.
if [[ -n "$previous" && -n "$changes" ]] &&
  [[ "$changes" == "$(git show "$previous:$chart_yaml" 2>/dev/null | changes_of - || true)" ]]; then
  changes=""
fi

if [[ -n "$app_version" ]]; then
  echo "App version: **$app_version**"
  echo
fi

if [[ -n "$changes" ]] && printf '%s\n' "$changes" | yq -e 'tag == "!!seq"' >/dev/null 2>&1; then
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
elif [[ -n "$changes" ]]; then
  # Not valid YAML (e.g. an entry starting with a backtick): use the "- " lines as they are.
  echo "### Changes"
  printf '%s\n' "$changes" | grep '^- ' || true
  echo
elif [[ -z "$previous" ]]; then
  yq '.description' "$chart_yaml"
  echo
fi

if [[ -n "$previous" ]]; then
  # One line per pull request that touched the chart, with its author. Commits without a
  # pull request (or without API access) are listed by their subject.
  declare -A seen=()
  prs=""
  while IFS=' ' read -r sha subject; do
    [[ "$subject" == "docs: update helm-docs" ]] && continue
    pr=""
    if command -v gh >/dev/null 2>&1; then
      pr=$(gh api "repos/$repo/commits/$sha/pulls" \
        --jq '[.[] | select(.merged_at != null)][0] | select(. != null) | "\(.number)\t\(.title)\t\(.user.login)"' 2>/dev/null || true)
    fi
    if [[ -n "$pr" ]]; then
      IFS=$'\t' read -r number title author <<<"$pr"
      [[ -n "${seen[$number]:-}" ]] && continue
      seen[$number]=1
      line="- $title (#$number)"
      # Credit the authors of the PR's commits before the PR's opener, so a contributor whose
      # commit was carried over into a maintainer's superseding PR is named too.
      # Commits Claude Code wrote carry the "claude" account; they are not credited.
      commit_authors=$(gh api "repos/$repo/pulls/$number/commits?per_page=100" \
        --jq '.[].author.login // empty' 2>/dev/null || true)
      credits=""
      declare -A credited=()
      for login in $commit_authors $author; do
        [[ "$login" == *"[bot]" || "$login" == "claude" || -n "${credited[$login]:-}" ]] && continue
        credited[$login]=1
        credits+="${credits:+, }[$login](https://github.com/$login)"
      done
      unset credited
      [[ -n "$credits" ]] && line+=" by $credits"
      prs+="$line"$'\n'
    else
      prs+="- $subject"$'\n'
    fi
  done < <(git log --no-merges --format='%H %s' "$previous..HEAD" -- "$chart_dir")
  if [[ -n "$prs" ]]; then
    echo "### Pull requests"
    printf '%s' "$prs"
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
