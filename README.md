# on-a-diet/homebrew-tap

[Homebrew](https://brew.sh) tap for **[onadiet](https://github.com/on-a-diet/onadiet)** — put your files on a diet: shrink PDFs, images, and folders under a size limit, locally and safely, with an honest before/after receipt.

## Install

```sh
brew tap on-a-diet/tap
brew install onadiet
```

Then:

```sh
diet report.pdf --to 5mb        # slim a PDF under a target, holding the quality floor
diet ./photos --to-each 500kb   # cap every image in a folder
diet checkup                    # which engines/codecs are available
```

Full usage: **[onadiet.pages.dev/docs.html](https://onadiet.pages.dev/docs.html)**.

## What this installs

The unscoped [`onadiet`](https://www.npmjs.com/package/onadiet) npm package (binary `diet`, alias `onadiet`) and its engine — pulled from the npm registry, built against Homebrew's `node`.

> **On the roadmap:** once onadiet graduates Homebrew's notability bar, it moves to `homebrew-core` and the `brew tap` step goes away — just `brew install onadiet`.

## How the formula follows npm

The formula is never edited by hand for a release. `.github/workflows/sync-formula.yml` runs every hour (and on
demand from the Actions tab, on `main` only) and moves `Formula/onadiet.rb` to the newest onadiet on npm, by itself,
once the new version passes the same tests a person would run:

```
 npm: onadiet X published by onadiet's release workflow
   │
   ▼  sync-formula.yml, hourly at :17
 ┌────────────────────────────────────────────────────────────────────┐
 │ 1. formula already at X?             ── yes → stop, nothing to do  │
 │    X older than the formula?         ── yes → red, never go back   │
 │    branch bump-onadiet-X exists?     ── yes → check its PR's age   │
 │ 2. main requires both test-bot checks, and auto-merge is on?       │
 │ 3. download the X tarball; its provenance must show onadiet's      │
 │    release workflow built these bytes from tag vX                  │
 │ 4. as the tap bot: push bump-onadiet-X (url + sha256 only),        │
 │    open the pull request, turn on auto-merge                       │
 │ 5. as GitHub Actions: approve the pull request                     │
 │    (4 or 5 failed? close the pull request and delete the branch,   │
 │     so the next hourly run starts over)                            │
 │ 6. as the tap bot: close bump pull requests for older versions     │
 └────────────────────────────────────────────────────────────────────┘
   │
   ▼  tests.yml: brew test-bot on macos-latest and ubuntu-24.04
 both pass ──► GitHub squash-merges the pull request ──► `brew upgrade onadiet` gets X
 one fails ──► the pull request stays open ──► the hourly run turns red after 3 hours
```

Why two identities. A pull request that GitHub Actions' own token opens has its test runs held until a person approves
them, and a pull request's author cannot approve it. So a GitHub App, the **tap bot**, pushes the branch and opens the
pull request, and the workflow's own token approves it. Main still needs one approval and both test-bot checks, for
every pull request, the tap bot's included. Two things here are expected rather than yet seen on this repository:
that the tap bot's pull requests run their tests without being held, and that the Actions approval counts as the
required review. If either is wrong, the bump stays open and the 3-hour alert fires.

What step 3 checks. `gh attestation verify` checks the Sigstore signature on the npm provenance record, that its
signing certificate names `on-a-diet/onadiet`, `.github/workflows/release.yml` and `refs/tags/vX` on a GitHub-hosted
runner, and that its sha512 digest is the digest of the tarball the workflow downloaded. The formula's `sha256` is
computed from those same bytes, so the formula pins exactly what the release workflow built. Someone who can publish
to npm but not push here can only point `latest` at a release the workflow built; step 1 refuses to move the formula
back to an older one.

What keeps a later commit out. Auto-merge is turned on with `--match-head-commit`, which GitHub checks when auto-merge
is enabled. After that, the guard against anyone pushing another commit to a bump branch is branch protection's
"dismiss stale approvals": the push removes the workflow's approval, and the pull request waits for a person.

### One-time setup

The workflow checks the first four rows itself: without the required checks or auto-merge it refuses to open a bump
(step 2), and without the App, its client ID or its key the token step fails. The last two rows it cannot read, so
they are on whoever changes the settings.

| Setting | Where |
| --- | --- |
| A GitHub App owned by `on-a-diet`, webhook off, repository permissions Contents and Pull requests: read and write, nothing else, installed on this repository only | the organization's Developer settings → GitHub Apps |
| Actions variable `TAP_BOT_CLIENT_ID`: the App's client ID; Actions secret `TAP_BOT_PRIVATE_KEY`: a private key generated for the App | this repository → Settings → Secrets and variables → Actions |
| Allow auto-merge | Settings → General → Pull Requests |
| Branch protection on `main`: require `test-bot (macos-latest)` and `test-bot (ubuntu-24.04)` from GitHub Actions | Settings → Branches |
| Branch protection on `main`: one approval, and dismiss stale approvals when new commits are pushed | Settings → Branches |
| Allow GitHub Actions to create and approve pull requests | Settings → Actions → General → Workflow permissions |

`.github/actionlint.yaml` declares `TAP_BOT_CLIENT_ID` for `brew style`, which refuses Actions variables it does not
know: rename the variable there too if you rename it.

The last setting is repository-wide: a workflow on any branch can approve a pull request with its own token, so anyone
who can push a branch here could use it to approve their own pull request. Keep write access to the people who may
merge. This workflow runs only from `main`, so a dispatch from another branch cannot use the tap bot's key.

### When it goes red

A failed scheduled run is the alert: GitHub notifies the person who last changed the workflow's `cron` line. GitHub
also turns scheduled workflows off after 60 days without activity in the repository; if onadiet goes that long
without a release, re-enable the workflow from the Actions tab. Every error the workflow raises, and what to do:

| Error | Meaning and fix |
| --- | --- |
| `could not read the current version from Formula/onadiet.rb` | The formula's `url` line no longer looks like `…/onadiet-X.tgz`. Fix the formula. |
| `npm's latest onadiet (X) is older than the formula's (Y)` | npm's `latest` tag was moved back. Find out who moved it and why; the formula stays at Y. |
| `bump pull request #N for onadiet X is still open after 3 hours` | Its tests failed or are held. Open #N: fix the cause and re-run, or close it and delete its branch so the next run starts over. |
| `branch bump-onadiet-X exists but has no open pull request` | The pull request was closed without merging. Delete the branch; the next run opens a new one. |
| `main does not require both brew test-bot checks` | Branch protection lost a required check (or the test matrix was renamed). Restore it; the workflow will not merge anything untested. |
| `auto-merge is off for this repository` | Turn Allow auto-merge back on. |
| `… not downloadable yet; the next hourly run retries` | npm had not served the tarball after six tries a minute apart. Nothing to do unless it repeats. |
| `could not fetch onadiet@X's provenance from npm; the next hourly run retries` | The npm registry did not answer after six tries. Nothing to do unless it repeats. |
| `onadiet@X has no provenance on npm` / `… provenance does not show onadiet's release workflow built it` | X was not published by the release workflow. Do not bump by hand: find out how X was published. |
| the `Get the tap bot's token` step fails | `TAP_BOT_CLIENT_ID` or `TAP_BOT_PRIVATE_KEY` is missing or wrong, or the App is not installed here. |
| the `Open…` or `Approve…` step fails | The pull request was closed and its branch deleted (step 5 in the figure); the next hourly run tries again. If it fails every hour, read the step's log: usually Allow auto-merge or "Allow GitHub Actions to create and approve pull requests" is off. |
| the `Close bump pull requests for older versions` step fails | The new bump is fine; close the older bump pull request by hand. |

## License

The formula in this tap is [Apache-2.0](https://github.com/on-a-diet/onadiet/blob/main/LICENSE), like onadiet itself.
