# Plan: getting the profanity filter into official Nuvio TV

Goal: the filter ships in the official Nuvio TV app for **Samsung Tizen and LG webOS** ([NuvioMedia/NuvioTVSmart](https://github.com/NuvioMedia/NuvioTVSmart)), so this fork's patched build is no longer needed. The other Nuvio apps (Android TV, Mobile, Desktop) are out of scope for now; notes for later are kept below.

## Where things stand

- **Upstream status (2026-11-28):**
  - Feature request: [NuvioTVSmart#1802](https://github.com/NuvioMedia/NuvioTVSmart/issues/1802).
  - Draft PR: [NuvioTVSmart#1803](https://github.com/NuvioMedia/NuvioTVSmart/pull/1803), from [SuperSurferNow/NuvioTVSmart](https://github.com/SuperSurferNow/NuvioTVSmart) `feature/profanity-filter`.
  - Both are waiting for a maintainer. The PR template check stays red until the request is approved, because the "Approved feature/change" box is left unticked on purpose.

- The filter works as a patch on Nuvio TV 1.4.9 (`tv-app/patches/0001-profanity-filter.patch`). This repo's workflow builds it for **Samsung Tizen (`.wgt`) and LG webOS (`.ipk`)**. It covers every subtitle path in that app: add-on, embedded, ASS/SSA, and native text tracks drawn by the TV itself.
- It is **off by default**. Until it is turned on in Settings, the app is identical to upstream: no details-page button, no Audio-menu entry, no rating lookups, no subtitle changes. Once on, nothing is filtered until a title is switched on by hand. Automatic TV-MA filtering is opt-in.
- Tested by unit tests, upstream's `npm test`, and in a desktop browser. **Not yet tested on a real Samsung or LG TV.** Upstream requires that, and the Samsung mute path is the riskiest part.

## Platforms

**Scope for now: Samsung Tizen and LG webOS**, which is the one Nuvio TV web app (plus browser development mode, which comes with it). The table and notes below on the other apps are for later.

Nuvio is four apps in four repositories, and they share no code. A filter in one does not reach the others.

| App | Repo | Platforms | Status |
|---|---|---|---|
| Nuvio TV (web) | NuvioMedia/NuvioTVSmart | Samsung Tizen, LG webOS, browser dev mode | **Built** (this repo). Tizen and webOS packages build. Browser-tested; not yet tested on real TVs. |
| Nuvio TV wrappers | NuvioTizen, NuvioTVTizenBrew, NuvioTVWebOS | Tizen/webOS launchers for the web app | No work: they get it automatically once NuvioTVSmart has it. |
| Nuvio Android TV | NuvioMedia/NuvioTV (Kotlin, Android only) | Android TV / Google TV | Later, **medium**. |
| Nuvio Mobile | NuvioMedia/NuvioMobile (Kotlin Multiplatform) | Android phones/tablets, iOS | Later, **medium-large**. |
| Nuvio Desktop (alpha) | NuvioMedia/NuvioDesktop (a fork of Mobile plus a desktop target) | Windows, macOS, Linux | Later, **large**. Best done after Mobile, from the same code. |

What carries over unchanged: the design, the settings (master switch off by default, manual or rated or all, per-title choices, censor style, first letter, word lists, mute length and padding), the word list and the matching rules. Each app needs its own player hooks.

- **Android TV (NuvioTV):**
  - **Censoring:** add a censor step beside the existing hearing-impaired filter (`SubtitleSdhFilter.kt` and `SdhFilteringTextOutput` in `PlayerRuntimeControllerInitialization.kt`) and in `PlayerSidecarSubtitles.kt`.
  - **Muting:** add-on subtitles are already parsed into timed cues, so muting can be scheduled ahead. Mute ExoPlayer with `player.volume = 0f` (the trailer player already does this) and mpv with its `mute` property (its `volume` is used by audio boost).
  - **Settings and UI:** settings go in `PlayerSettingsDataStore.kt` and sync automatically; the per-title button goes in `HeroSection.kt`.
  - **Known limit:** subtitles drawn by libass bypass the text hooks.
- **Mobile (Android and iOS):** the player interface already has `setMuted()`.
  - **Muting:** mpv implements it on both platforms. The Android ExoPlayer engine does not yet, so it needs `volume = 0f`.
  - **Censoring:** goes in `CueNormalizingTextOutput.processCue`, which already runs the hearing-impaired filter.
  - **Mute timeline:** reuse the common subtitle parser that Auto Sync already uses.
  - **Settings sync:** new keys must be added by hand to `syncKeys`, export and import, on both Android and iOS.
  - **iOS limit:** when mpv draws subtitles itself the text never reaches the app, so censoring needs the styled subtitle overlay forced on while filtering.
- **Desktop:** muting is easy (`setVolume(0)` or a new mute call in the native bridge). Censoring the displayed text needs new code in all three native bridges (Windows, macOS, Linux), or an app-drawn subtitle overlay.

To keep all apps behaving the same:
- Move the word list and its tests into one data file (JSON word list plus a table of inputs and expected outputs), copied into each repo. The JavaScript tests become the shared reference.
- Use the same settings key names everywhere. Profile settings sync per platform (`p_platform` = tv, mobile or desktop), so matching names keep choices consistent for users.

Order: Nuvio TV (Tizen + webOS) now. If the maintainers answer on #2798 that Android TV must come first ("Smart TV follows Android TV as the reference"), Android TV becomes the next step; Mobile and Desktop after that. Each repo has the same rule: an approved Feature Request before any PR.

Later, speech recognition: Nuvio already mirrors speech-recognition models (NuvioMedia/speech-models) for its audio-based subtitle Auto Sync. That could give exact word timing without subtitles. Worth raising once the subtitle version is accepted.

## Where the code lives

- **This repo** (`SuperSurferNow/nuvio-tv-profanity-filter`) holds the filter as a patch on a Nuvio TV release tag, plus the workflow that builds the Samsung and LG packages for personal use.
- **The pull request** comes from a fork of `NuvioMedia/NuvioTVSmart` (`SuperSurferNow/NuvioTVSmart`), with the change as real commits on a branch made from upstream `main`. `tv-app/upstream-pr/` holds those commits as a patch series.

Once the feature ships in official Nuvio, this repo is no longer needed.

## The gate: approval before any PR

Upstream's `CONTRIBUTING.md` is strict:

- New features need a **Feature Request issue with explicit maintainer approval first**. Unapproved feature PRs "will not be reviewed at all and will be closed immediately".
- Playback, subtitle, behavior and packaging changes each need that approval too, and this feature touches all four.

The maintainer has also said how they decide (WhiteGiso on NuvioTVSmart#1143):

> If you are asking for behaviour that Android TV does not have, please open that request in the Android TV repository — Smart TV follows Android TV as the reference.

They also turn down Smart TV features that the TV platform cannot do safely (#1266, #1321, #1279). The request already exists on the Android side: [NuvioTV#2798](https://github.com/NuvioMedia/NuvioTV/issues/2798). It is open, has no maintainer reply, and nobody is assigned.

So the order is:

1. **Comment on NuvioTV#2798 (Android repo).** Say a working Smart TV version exists, link this repo, and ask whether the feature is wanted for Android TV and Smart TV. Draft below.
2. **Open a Feature Request in NuvioTVSmart** that links #2798 and asks for explicit approval to submit the Smart TV implementation. Draft below.
3. **Wait for an explicit "approved"**. An `enhancement` label is not approval.
4. Only then prepare and open the PR.

If the answer is "Android first", the Android TV app would need the feature too. On Android it is simpler, because ExoPlayer can mute the player itself without muting the TV. That is a separate Kotlin project. Offer it only if you want to take it on.

## Quirks to sort out before the PR

These are what a maintainer would ask about. Each one is either fixed already or a decision for the PR.

| # | Quirk | Status / plan |
|---|---|---|
| 1 | Costs for users who never use it (TMDB rating lookups on every playback, a details-page button, an Audio-menu entry). | **Fixed.** All gated behind the off-by-default switch, and tested: 0 TMDB requests, upstream's two Audio controls, no button. |
| 2 | Samsung mute: AVPlay has no per-player volume, so the whole TV is muted. The `tv.audio` privilege is deprecated since Tizen 5.0, and some TVs ignore or refuse it. | Verified mute, then a volume-0 fallback, plus an on-screen reason if both fail. **Needs real-TV results** (your Samsung, plus other models and years if possible). The fallback can flash the TV's volume bar. |
| 3 | Adds the `tv.audio` privilege to `config.xml`, a packaging change. | Say so in the PR; it needs explicit approval. If the mute works on current firmware without it, drop it. |
| 4 | LG webOS: the mute uses the video element's volume. The DTS-to-audio conversion reloads the same element, so the mute survives it. | `.ipk` builds and the code paths are covered. Browser-tested (native text tracks are censored and muted); **not yet tested on an LG TV**. |
| 5 | Strings were inline English fallbacks, so `t()` logged "Missing translation" once per key. | **Fixed.** All 78 strings are in `res/values/strings.xml` (Android format), and none are missing at runtime. |
| 6 | Settings are device-local (`profanityFilterSettings`), not cloud-synced with the other player settings. | Ask the maintainer. Parity with Android sync would need agreed keys in `profileSettingsSync`. Local-only is simpler to review. |
| 7 | Word matching is English-only. Other languages give false positives: German *hell* means "bright", Dutch *dam* is a common word. | Before the PR, only filter when the subtitle track is English (or unknown). The hidden timing subtitle is already English-only. |
| 8 | Built-in word list includes slurs (needed to filter them) and the substitution style changes dialogue text. | Mention in the PR. Maintainers may want the list in a separate data file. |
| 9 | While filtering, subtitles render through the HTML overlay (needed to censor text), which changes the render path for that title. | Disclose it. It is limited to filtered titles. |
| 10 | "Mute with subtitles off" fetches one extra English add-on subtitle per episode. | Consider making it default-off upstream, or keep it and document it. |
| 11 | Upstream moves fast. The patch is on 1.4.9, which already pulled in the conflicts `main` had: the CSS file is now `components-67.css` (65 and 66 are upstream's), the filter button sits after upstream's new rating button, and the filter tests are added to the new `npm test` script. | Rebase again onto `main` right before opening the PR. Check the details-row layout with the rating button on a real TV (or keep the per-title switch in the Audio menu and a hold-menu entry only). |
| 12 | One large change (about 2,800 lines, 33 files). Upstream wants small, focused PRs. | Ready as four focused commits (core, settings, player, details page) in `tv-app/upstream-pr/`. Offer to split them into separate PRs if the maintainer prefers. |
| 13 | Code comments credit Kodi Mute Profanity, vulgarr, Advanced Profanity Filter and Clean Media Player for ideas. | Keep or trim, whichever the reviewer prefers. No code was copied from them. |
| 14 | If a user had an older build, the migration keeps their filter on. | Upstream users have no stored settings, so they always start off. The migration code can be dropped from the PR. |

## The prepared pull request

`tv-app/upstream-pr/` holds the change ready to submit:
- four commits on top of upstream `main` (see `BASE_COMMIT`) as a `git am` patch series;
- the PR description filled in per upstream's template (`PULL_REQUEST.md`; the TODOs are the approval link and real-TV results);
- screenshots.

Upstream's lint, formatting, i18n and full `npm test` pass on it. Its `README.md` has the exact steps once the fork and the approval exist.

## PR checklist (once approved)

1. Fork, branch from `main`, apply the change, and resolve the conflicts in quirk 11.
2. Fix quirks 5 and 7. Settle 3, 4, 6, 10 and 12 with the maintainer.
3. Run `npm run lint`, `npm test`, `npm run format:check` (the pre-commit hook), `npm run package:tizen` and `npm run package:webos`.
4. Install the built `.wgt` on a Samsung TV and the `.ipk` on an LG TV, and record: model, OS version, install method, stream types tried (MKV via AVPlay, HLS via hls.js), and subtitle sources (add-on, embedded SRT, ASS, image-based).
5. Fill in **every** section of `.github/PULL_REQUEST_TEMPLATE.md` (a workflow checks it):
   - **PR type:** "Approved feature/change", with the approval linked.
   - **Affected areas:** Shared web app, Samsung Tizen, (LG webOS), Playback, Audio tracks, Subtitles, UI/Layout, Packaging/Build.
   - **Impact boxes:** UI, behavior and playback changes "have explicit maintainer approval"; Tizen `.wgt` packaging changed (privilege).
   - **Screenshots:** before/after for Settings, the Audio menu, the details page and the "Filtered" badge.
   - **Regression risk:** zero changes while off; TV mute side effects; render-path change while filtering.
6. Keep the PR to this feature only. No drive-by fixes or reformatting of upstream files.

## What happens if upstream says no

Nothing breaks. This repo keeps building the patched app for your TV. On each new Nuvio release, bump `tv-app/UPSTREAM_TAG` and refresh the patch (steps in `tv-app/README.md`).

---

## Draft: comment for NuvioTV#2798 (Android repo)

> I built this for the Smart TV app (Samsung Tizen and LG webOS) and it works in a fork: https://github.com/SuperSurferNow/nuvio-tv-profanity-filter
>
> How it works: it reads the active subtitle track (or a hidden English add-on subtitle when subtitles are off), finds listed words, and mutes the audio around each word, estimating the word's position in the cue with configurable padding, or for the whole cue. It can also censor the subtitle text (`****`, `[bleep]`, substitute words, or remove). Word lists (strong, slurs, mild, religious) can be toggled, and there are custom and allowed words. It is off by default and switched on per title from the details page or the player's Audio menu, with optional automatic filtering for TV-MA.
>
> Since Smart TV follows Android TV as the reference: would you want this feature in Nuvio? If so, I'd like to open a feature request on NuvioTVSmart (Tizen + webOS) to get approval for a PR there. I've also mapped where it would hook into the Android TV app (beside the existing SDH filter, with ExoPlayer `volume`/mpv `mute` for muting) if you'd rather have it there first.

## Draft: Feature Request for NuvioTVSmart

Title: `[Feature]: Optional profanity filter (mute + censor) driven by subtitles`

Template fields:

- **Area:** Subtitles. **Platforms:** Samsung Tizen, LG webOS, Browser development mode, Shared web app.
- **Problem statement:** Families who want to watch mature titles without strong language currently have no way to do it in Nuvio. The only options are external hardware filters or other players (Kodi's Mute Profanity, vulgarr for Plex/Jellyfin). Android TV request: NuvioMedia/NuvioTV#2798.
- **Proposed solution:** An optional filter, **off by default**, under Settings → Playback → Profanity Filter.
  - It uses the active subtitle cues (or a hidden English add-on subtitle when subtitles are off) to mute audio around listed words.
  - It can also censor the subtitle text.
  - Per-title on/off is available from the details page and the player Audio menu, with optional automatic filtering for chosen ratings (TV-MA).
  - While off it does nothing: no UI, no network, no subtitle or playback changes.
  - A working implementation exists, with unit tests; upstream `npm test` passes.
- **Platform notes:**
  - Tizen AVPlay has no per-player volume, so the TV audio control is used: mute is verified, with a volume-0 fallback, and failures are reported on screen. This needs the `tv.audio` privilege (deprecated since Tizen 5.0).
  - HTML5 playback (webOS, hls.js) mutes the element, plus the audio-boost gain node.
  - Filtered titles render subtitles through the HTML overlay.
- **Compatibility risks:** TV-wide mute on Tizen; some models may refuse it. The details-page button row now also holds the rating button. Matching is English-only.
- **Implement it yourself?** "Yes, but I understand implementation still needs maintainer approval."
- **Alternatives considered:**
  - A Stremio subtitles add-on: it can censor text but cannot mute.
  - A plugin: plugins only provide streams.
  - Speech recognition: too heavy for TVs.
- **Additional context:** link to the fork and screenshots.
