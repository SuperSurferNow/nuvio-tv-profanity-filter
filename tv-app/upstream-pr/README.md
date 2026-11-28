# Ready-to-send pull request for NuvioMedia/NuvioTVSmart

This folder holds the profanity filter as it should be submitted upstream:
- four focused commits on top of upstream `main` at the commit in `BASE_COMMIT` (Nuvio TV 1.4.9);
- the PR description, following upstream's template;
- screenshots.

## Status

- **Feature request:** [NuvioMedia/NuvioTVSmart#1802](https://github.com/NuvioMedia/NuvioTVSmart/issues/1802), waiting for maintainer approval.
- **Pull request:** [NuvioMedia/NuvioTVSmart#1803](https://github.com/NuvioMedia/NuvioTVSmart/pull/1803), a **draft**. It comes from the `feature/profanity-filter` branch of the fork [SuperSurferNow/NuvioTVSmart](https://github.com/SuperSurferNow/NuvioTVSmart). Mark it ready for review only after #1802 is approved, then tick the approval boxes in its description.
- **Still to add to the PR:** a re-test of the current build on a Samsung TV (model, Tizen version, result), and an LG TV if possible.

## Updating the pull request

```sh
cd NuvioTVSmart   # the fork clone
git fetch upstream && git switch feature/profanity-filter
git rebase upstream/main   # fix conflicts, then: npm ci && npm run lint && npm test
git push --force-with-lease
```

## Keeping it current

When upstream moves on, re-apply the series onto the new `main` (`git am --3way`), run the checks, and write it back with `git format-patch upstream/main -o tv-app/upstream-pr`. The single-file patch in `../patches/` (used for this repo's own builds) is the same change squashed onto the release tag. Keep the two in sync.
