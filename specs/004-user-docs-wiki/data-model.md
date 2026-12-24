# Documentation Artifact Model

| Artifact | Identity and contents | Validation |
| --- | --- | --- |
| Guide source | `docs/user-guide.md`, with the covered app version, a link to the corresponding source revision, run instructions, troubleshooting and logging guidance. | Verify the commands, filenames and outcomes against the script and applicable contracts at that revision. |
| Published guide | GitHub Wiki page **User Guide** with a canonical URL and a GitHub wiki revision. Published Markdown derives from the reviewed source. | Verify the rendered page and compare its content to the approved draft. Preserve the page URL when updating. |
| README entry | One descriptive link in or near **Run**, pointing directly to the published guide. | Follow the link from the GitHub README with intended reader access. |
| Validation record | Source revision, app version, wiki revision, host and runtime, scenario results and any blocked checks. | Evidence identifies the tested version and distinguishes local validation from published-page checks. |

The publication moves from draft to reviewed to published once the page is visible to intended readers. A later update reuses the page and records a new wiki revision. The application continues to use the file and behavior contracts linked from the [publication contract](contracts/wiki-guide.md).
