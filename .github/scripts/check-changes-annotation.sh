#!/usr/bin/env bash
# Fails when a changed chart's artifacthub.io/changes annotation is empty or identical
# to the target branch. The annotation becomes the GitHub release notes, so a version
# bump with an untouched list would publish the previous release's notes.
#
# Usage: check-changes-annotation.sh <target-ref> <chart-dir>...
set -euo pipefail

target="${1:?usage: check-changes-annotation.sh <target-ref> <chart-dir>...}"
shift

status=0
for chart_dir in "$@"; do
  chart_yaml="$chart_dir/Chart.yaml"
  current=$(yq '.annotations["artifacthub.io/changes"] // ""' "$chart_yaml")
  previous=$(git show "$target:$chart_yaml" 2>/dev/null | yq '.annotations["artifacthub.io/changes"] // ""' || true)

  if [[ -z "$current" ]]; then
    echo "::error file=$chart_yaml::$chart_dir: add an artifacthub.io/changes annotation listing this release's changes; it becomes the release notes."
    status=1
  elif [[ "$current" == "$previous" ]]; then
    echo "::error file=$chart_yaml::$chart_dir: artifacthub.io/changes is unchanged from $target. Replace it with this release's changes; it becomes the release notes."
    status=1
  else
    echo "$chart_dir: artifacthub.io/changes updated"
  fi
done
exit "$status"
