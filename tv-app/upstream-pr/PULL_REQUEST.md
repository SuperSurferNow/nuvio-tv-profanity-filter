## Summary

Adds an optional, **off-by-default** profanity filter. When the user turns it on and enables it for a title, it uses the active subtitles to mute the audio around listed words and to censor them in the subtitle text. While it is off, nothing changes: no UI, no rating lookups, no subtitle or playback changes.

## PR type

- [ ] Translation/localization only
- [ ] Critical bug fix
- [ ] Approved feature/change <!-- ticked only once approved in #1802 -->

## Affected area

- [x] Shared web app
- [x] Samsung Tizen
- [x] LG webOS
- [x] Browser development mode
- [x] Playback
- [x] Audio tracks
- [x] Subtitles
- [ ] Focus / Remote navigation
- [x] UI / Layout
- [ ] Resume / Watch progress
- [ ] Continue Watching
- [ ] Next Episode / Auto-play
- [x] Packaging / Build
- [ ] Nuvio TV Installer compatibility
- [ ] webOS Homebrew wrapper
- [ ] Documentation
- [ ] Other

## Why

Families who want to watch mature titles without strong language have no option in Nuvio today. The alternatives are external hardware filters or other players (Kodi's Mute Profanity add-on, vulgarr for Plex/Jellyfin). The same request exists for Android TV: NuvioMedia/NuvioTV#2798.

## Issue or approval

**Approval requested in #1802** (feature request), not approved yet. This PR is a draft so the code can be reviewed alongside that request; I'll only mark it ready if it's approved. Related: NuvioMedia/NuvioTV#2798.

## Reproduction steps

Not a bug fix. To try the feature:

1. Settings → Playback → Profanity Filter → turn **Profanity filter** on.
2. Open a title's details page and press the new mute button, or use **Profanity filter: On** in the player's Audio menu.
3. Play an episode with English subtitles that contain profanity.

## Old behavior

No way to filter profanity.

## New behavior

- **Settings → Playback → Profanity Filter** (new group, collapsed). It holds a master switch, **off by default**. When on:
  - **Filter titles:** *Only titles I switch on* (default), *Titles with mature ratings* (TV-MA by default; R, NC-17, TV-14 and PG-13 can be added; the rating comes from the meta or TMDB), or *All titles*.
  - **When a word is found:** mute audio and censor subtitles (default), censor only, or mute only.
  - **Subtitle censoring:** stars (`****`, default), family-friendly words, `[bleep]`, or remove the word. **Show first letter** (`f***`) is off by default.
  - **Word lists:** strong language, slurs, mild language (on), religious exclamations (off). Plus extra words (with `*` wildcards) and allowed words.
  - **Mute length:** just the word (estimated from its position in the cue) or the whole line. **Extra mute time:** 0–1000 ms, default 250 ms.
  - **Mute with subtitles off:** loads one English add-on subtitle in the background for timing only. **"Filtered" badge** while muted.
  - The list of per-title choices, with reset.
- **Details page:** a mute button after the library and rating buttons, plus a status line while the filter is on for the title. Hidden while the filter is off.
- **Player Audio menu:** a third control, **Profanity filter: On/Off** for the current title. Not added while the filter is off, so the menu is unchanged by default.
- **Player:**
  - **Censoring:** text is censored in the HTML overlay, ASS/SSA (the text is masked before ass.js sees it), and native text tracks, in the same place where Strip SDH runs.
  - **Mute timing:** cues are read ahead to time the mute. Tizen's AVPlay subtitle callback is used for live cues when no cue list exists.
  - **Audio restore:** audio always comes back on pause, seek, exit and when the app is hidden.

## Platform impact

- **Samsung Tizen:**
  - **Muting:** AVPlay has no per-player volume, so the filter uses `tizen.tvaudiocontrol`. Each mute is checked with `isMute()`, falls back to `setVolume(0)`, and the previous volume is restored afterwards.
  - **Failures:** if neither works, the player shows the reason once.
  - **Privilege:** adds `http://tizen.org/privilege/tv.audio` to `config.xml` (deprecated since Tizen 5.0, see Regression risk).
  - **Subtitle rendering:** filtered titles render subtitles through the HTML overlay so the text can be censored.
- **LG webOS:** mutes the video element's volume (and the audio-boost gain node). The DTS audio conversion reloads the same element, so the mute holds through it.
- **Browser development mode:** native `<track>` cues are censored and muted, same as webOS.
- **Installer / packaging:** `scripts/package-tizen.mjs` adds the `tv.audio` privilege. No app ID, signing or release-flow changes.
- **Wrapper repositories:** none.

## UI / behavior / playback impact

- [ ] No UI change
- [ ] No behavior change
- [ ] No playback change
- [ ] UI changed only to fix a documented glitch/bug
- [ ] Behavior changed only to fix a documented bug/regression
- [ ] Playback changed only to fix a documented bug/regression
- [ ] UI change has explicit maintainer approval <!-- ticked only once approved in #1802 -->
- [ ] Behavior change has explicit maintainer approval <!-- ticked only once approved in #1802 -->
- [ ] Playback change has explicit maintainer approval <!-- ticked only once approved in #1802 -->

## Installer, packaging, or wrapper impact

- [ ] No installer, packaging, or wrapper impact
- [x] Tizen `.wgt` packaging changed
- [ ] webOS `.ipk` packaging changed
- [ ] App identifiers or metadata changed
- [ ] `local.properties` / environment handling changed
- [ ] `sync:tizen` changed
- [ ] `sync:webos` changed
- [ ] Nuvio TV Installer compatibility changed
- [ ] webOS Homebrew metadata support changed

## Policy check

- [x] I have read and understood `CONTRIBUTING.md`.
- [ ] This PR fits the current PR policy or has explicit maintainer approval. <!-- ticked only once approved in #1802 -->
- [x] This PR is small, focused, and limited to one issue. <!-- One feature, in four commits: core, settings, player, details page. Happy to split into separate PRs. -->
- [x] This PR does not bundle unrelated refactors, cleanups, formatting, or drive-by changes.
- [x] This PR does not add dependencies, architecture changes, platform rewrites, installer rewrites, or broad refactors without approval.
- [ ] This PR does not change UI unless it fixes a linked glitch/bug or has explicit approval. <!-- ticked only once approved in #1802 -->
- [ ] This PR does not change behavior unless it fixes a linked bug/regression or has explicit approval. <!-- ticked only once approved in #1802 -->
- [ ] This PR does not change playback unless it fixes a linked bug/regression or has explicit approval. <!-- ticked only once approved in #1802 -->
- [ ] This PR does not change installer, packaging, app identifiers, release flow, or wrapper behavior without clear need or approval. <!-- ticked only once approved in #1802 -->
- [x] I included a linked issue, reproduction steps, and testing notes if this is a critical bug fix.
- [x] I listed the testing performed below.

## Scope boundaries

- No changes to playback while the filter is off: no new listeners, timers or network requests.
- Matching is English only.
- Settings are device-local and per profile (key `profanityFilterSettings`), not part of the cloud-synced player settings. Happy to move them into profile settings sync if you prefer.
- Not included: speech recognition, or the Android TV / Mobile / Desktop apps.

## Testing

### Devices / platforms tested

- **Chromium (Playwright, headless) on Linux, browser development mode:** the Manual test flow below, re-run on this branch (rebased on `main` at `25dfae43`).
- **Samsung TV, earlier build of this change, installed with the Nuvio TV Installer (Custom Installation):**
  - Censoring worked, but muting did not. The cause is unconfirmed.
  - The likely suspect is `tvaudiocontrol.setMute` not muting. So this version checks the mute, falls back to `setVolume(0)`, and shows the reason on screen if both fail.
  - This version has **not** been re-tested on that TV yet, and I'll add the model, the Tizen version and the result here.
- **LG webOS:** not tested on hardware yet. The `.ipk` builds, and the webOS code paths (element volume, native text tracks) were exercised in the browser.

### Commands tested

```sh
npm run lint
npm test            # includes the new profanityFilter / profanityMuteController / profanityFilterStore tests
                    # (homeHeroBackdropBitmap.test.mjs fails intermittently under load; it does on unmodified main too)
npx prettier --check <changed files>
npm run build
npm run package:tizen
npm run package:webos
```

## Manual test flow

1. Fresh profile: Settings → Playback → Profanity Filter shows only the switch, off. The details page has no new button, and the player Audio menu has its two usual controls. A network capture shows 0 TMDB requests from the filter.
2. Turn the switch on: the options appear. The details page shows the mute button; pressing it switches the title on and shows "Profanity filter on · Set for this title".
3. Play a stream with a subtitle containing "What the fuck is going on here?":
   - The overlay shows "What the **** is going on here?".
   - The video volume is 0 only around the word (about 6.6–7.5 s for a 6–9 s cue).
   - The "Filtered" badge shows while muted.
4. The same with a native `<track>` subtitle: the native cue text is censored and the mute timing matches.
5. Audio menu → Profanity filter: Off: censoring and muting stop immediately; On: they resume.
6. Clean lines ("Class assassin passes the glass") are untouched.

## Screenshots / Video

**Settings, default (off)**

![Settings, default (off)](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/1-settings-off-default.png)

**Settings, on**

![Settings, on](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/2-settings-on.png)

**Settings, censoring options**

![Settings, censoring options](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/3-settings-on-options.png)

**Details page switch**

![Details page switch](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/4-details-switch-on.png)

**Player Audio menu**

![Player Audio menu](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/5-player-audio-menu.png)

**Player muted, censored subtitle, Filtered badge**

![Player muted, censored subtitle, Filtered badge](https://raw.githubusercontent.com/SuperSurferNow/nuvio-tv-profanity-filter/8e9b6de7b4d4cb108a6aca905116c3f5baa2d428/tv-app/upstream-pr/screenshots/6-player-muted-censored.png)

## Logs

Not applicable.

## Regression risk

- **While off (default):** none expected. The filter returns before creating any state, and the other hooks are guarded no-ops.
- **While on, Tizen:**
  - The whole TV is muted briefly.
  - The volume fallback may show the TV volume bar.
  - `tv.audio` is deprecated and some models may refuse it; the player then explains why.
  - Subtitles for filtered titles render through the HTML overlay.
- **While on, webOS/browser:** the element volume is changed and restored; `muted`, which the startup audio gate owns, is not touched.
- **Detection:** muting is only as accurate as subtitle timing.

## Breaking changes

None.

## Linked issues

Approval requested in #1802. Related: NuvioMedia/NuvioTV#2798.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

