# GitHub releases

Release Please uses [Conventional Commits](https://www.conventionalcommits.org/)
on `main` to propose a release PR. It updates the changelog, the version
manifest, and the annotated CLI, documentation and test versions. The Windows
validation job runs both harnesses on Windows PowerShell 5.1 and PowerShell 7.
After a maintainer merges the release PR and validation passes on `main`,
Release Please creates the version tag and GitHub Release.

## First release

1. In GitHub **Settings → Actions → General**, enable **Allow GitHub Actions to
   create and approve pull requests**. Organization policy may control this
   setting. The workflow uses the repository's built-in `GITHUB_TOKEN`.
2. Merge the release preparation into `main`. Preserve a releasable Conventional
   Commit such as `feat: prepare the first stable bootstrapper release` in the
   merge history. The manifest starts empty because the project has no published
   release, and the configuration sets the first release to `1.0.0`.
3. Review the generated release PR and its version and changelog. If GitHub
   requests approval for the bot PR's workflow runs, approve them and check the
   results before merging. After merge, check that the workflow published
   `v1.0.0` from the validated revision.

The GitHub Wiki has its own revision history. At publication, update it from the
[repository user guide](../user-guide.md), point its source link at the release
tag or exact commit, and verify the published page. [Wiki publication contract](../../specs/004-user-docs-wiki/contracts/wiki-guide.md)

Onyx Open Labs maintains the workflow. Review upstream action changes and update
the pinned commit SHAs deliberately. [Release Please Action](https://github.com/googleapis/release-please-action)
