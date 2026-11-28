# Ready-to-send pull request for NuvioMedia/NuvioTVSmart

This folder holds the profanity filter as it should be submitted upstream:
- four focused commits on top of upstream `main` at the commit in `BASE_COMMIT` (Nuvio TV 1.4.9);
- the PR description, following upstream's template;
- screenshots.

## What is still needed before it can be opened

1. **An approved feature request.** Upstream's `CONTRIBUTING.md` closes feature PRs that lack one without review. The PR template also has a workflow check for it. Post the drafts in `../../docs/upstreaming-plan.md`, then wait for a maintainer's explicit approval.
2. **A fork.** On https://github.com/NuvioMedia/NuvioTVSmart press **Fork**, keeping the default name.
3. **Real TV results.** Install the packages from this repo's `tv-<version>-profanity-filter` release on a Samsung and/or an LG TV, then fill in the TODOs in `PULL_REQUEST.md`.

## Opening it

A Claude session can do this once the fork exists. By hand:

```sh
git clone https://github.com/<you>/NuvioTVSmart && cd NuvioTVSmart
git remote add upstream https://github.com/NuvioMedia/NuvioTVSmart
git fetch upstream && git switch -c feature/profanity-filter upstream/main
git am /path/to/tv-app/upstream-pr/*.patch     # if main moved on: git am --3way, fix conflicts, git am --continue
npm ci && npm run lint && npm test
git push -u origin feature/profanity-filter
```

Then open a PR from `<you>:feature/profanity-filter` to `NuvioMedia:main`, with `PULL_REQUEST.md` as the description and the screenshots attached.

## Keeping it current

When upstream moves on, re-apply the series onto the new `main` (`git am --3way`), run the checks, and write it back with `git format-patch upstream/main -o tv-app/upstream-pr`. The single-file patch in `../patches/` (used for this repo's own builds) is the same change squashed onto the release tag. Keep the two in sync.
