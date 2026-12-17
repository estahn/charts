## Purpose

<!-- Describe the issue this PR is trying to solve.  -->

## Changes

<!--
> Provide an overview of changes introduced.

* _change 1_
* ...
-->

## Testing

<!-- Please describe how you tested that your change works as expected. -->

## Code Author Checklist

- [ ] Bump the chart version (`Chart.yaml` -> `version`)
- [ ] JSON Schema updated (`values.schema.json`)
- [ ] Update `README.md` via [helm-docs](https://github.com/norwoodj/helm-docs) (or `make prep`)
- [ ] Run `pre-commit run --all-files` via [pre-commit](https://pre-commit.com/) (or `make prep`)
- [ ] Update Artifacthub annotation (`Chart.yaml` -> `artifacthub.io/changes`, `artifacthub.io/images`). List only this release's changes: they become the GitHub release notes.
