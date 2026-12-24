# Research for the User Documentation Wiki

## Publication and ownership

Use a single Markdown page titled **User Guide** on the project GitHub Wiki. Draft it in `docs/user-guide.md` so changes can be reviewed alongside the software they describe. Use the wiki editor to publish the reviewed source. If the wiki has no pages, initialize its Home page with a link to the guide. Preserve existing pages and confirm the generated guide URL before exposing the README link. GitHub also supports publishing through the separate wiki Git repository. The editor is sufficient for one page and avoids a separate publishing workflow. [GitHub wiki publishing documentation](https://docs.github.com/en/communities/documenting-your-project-with-wikis/adding-or-editing-wiki-pages)

GitHub repository metadata confirms that `onyx-open-labs/solution-bootstrapper-cli` is public and its default branch is `main`. GitHub makes a public repository’s wiki publicly readable. The project wiki could not be opened through the planning web check. Verify wiki enablement, existing pages, publisher access and anonymous readability during delivery. [GitHub wiki visibility documentation](https://docs.github.com/en/communities/documenting-your-project-with-wikis/about-wikis)

## Version and runtime evidence

Use the latest reader-facing revision at publication. The planning baseline is app version `0.4.0`. Confirm the version in the script and README before publishing, then link the guide to the verified tag or commit. A link to the moving default branch could lead readers to commands or expected results for a different version. Use the script, [runtime decision](../../docs/decisions/welcome-script.md), [console contract](../001-welcome-script/contracts/console.md), [scaffold contract](../003-scaffold-folders/contracts/scaffold.md), and [logging contract](../002-console-logging/contracts/console-logging.md) as evidence for supported behavior.

## Reader checks

Use a disposable copy of the script and separate disposable target directories. Real terminal checks establish that a reader can follow the examples and make both prompt choices. Existing harnesses corroborate redirected-input failure, scaffold behavior and logging. A harness-only check would leave the interactive instructions and the GitHub reader path unverified.

## Implementation baseline

The local README and script both report version 0.4.0. The pinned public source is
commit `450aec37728ccd96ee63623a7da2be9990c8329a` on `develop`. Its script blob matches
the checked-out script. The public `main` branch currently does not contain this
version.

GitHub reports the wiki is enabled. Its existing wiki repository contains only
`Home.md` at revision `7dc8469d1d8bf406d6d562e3b4e46ebf6757aee7`. The GitHub connector
reports repository admin and push permission. The GitHub CLI credential returned
HTTP 401, so publication needs a working editor session or a separate authorized
Git credential.
