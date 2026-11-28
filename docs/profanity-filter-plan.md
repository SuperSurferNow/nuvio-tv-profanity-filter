# Plan: Profanity filter for Nuvio TV (Samsung Tizen / LG webOS)

> **Status:** Part 2 (in-player mute + censor) is implemented for Samsung Tizen in [`tv-app/`](../tv-app/README.md). The add-on in Part 1 and speech recognition are not built yet.

## Does one already exist? (checked 2026-11-22)

No.

- The only request for it is [NuvioMedia/NuvioTV#2798](https://github.com/NuvioMedia/NuvioTV/issues/2798) ("auto-mute audio when profanity is detected in the active subtitle stream"). It was opened Jul 28 2026 and is still open, with no maintainer reply and no linked PR. A search of the Nuvio issues for "profanity" turns up nothing else.
- No Stremio or Nuvio addon or plugin for this turned up. Similar tools exist only for other players: Kodi "Mute Profanity", vulgarr for Plex/Jellyfin, browser extensions for Netflix/YouTube, and Clean Media Player.

## Why there are two parts

A Nuvio **addon** (Stremio protocol) can only *serve data*: catalogs, streams and **subtitles**. It cannot control the player, so it cannot mute audio. A Nuvio **plugin** runs on the TV, but it only supplies stream sources. So:

| Goal | Where it has to live | Effort |
|---|---|---|
| Profanity masked in subtitle text (`f***`) | A subtitles addon (works with stock Nuvio) | Small |
| Audio muted when a swear word is spoken | The player itself: a fork/PR of [NuvioTVSmart](https://github.com/NuvioMedia/NuvioTVSmart) (GPL-3.0) | Medium |

## Part 1: "Clean Subs" subtitles addon (works today)

The stock app already pulls subtitles from addons: `js/data/repository/subtitleRepository.js` and `playerScreenMethods-68-load-subtitles.js`.

1. A small Node service built on `stremio-addon-sdk` whose manifest declares `resources: ["subtitles"]` and `types: ["movie","series"]`, with IMDb `tt` ids.
2. On `/subtitles/{type}/{id}.json` it fetches upstream subtitles (OpenSubtitles REST API, or proxies another subtitles addon). Each entry points at its own `/sub/{hash}.vtt` URL.
3. On `/sub/...` it downloads the SRT/VTT, parses the cues, and runs the filter. The filter has a word list plus regexes for obfuscated forms (`f*ck`, `sh1t`), whole-word matching, and a user allow/block list passed in the manifest config URL. It masks matches (`f***` or `[bleep]`) and returns VTT.
4. It labels tracks like "English (Clean)" so they are easy to pick.
5. Hosting: a free container (Render/Fly/ElfHosted) or a Raspberry Pi on the LAN. Install it in Nuvio from Settings → Addons → Add Addon → paste the manifest URL.
6. Bonus endpoint: `/mute/{hash}.json` returns `[{start,end}]` ranges, which Part 2 can use.

## Part 2: Mute audio in the player (fork of NuvioTVSmart)

The relevant code already exists in the app:

- `js/ui/screens/player/htmlSubtitleCueIndex.js`: a sorted cue index with `start`, `end` and text, and it already knows the "next cue boundary". That makes it a good place to schedule mutes.
- `playerScreenMethods-46-schedule-html-subtitle-overlay-render.js`: the render loop that walks the cues.
- `js/core/player/playerController.js` plus engines: HTML5 `<video>` on webOS, AVPlay on Tizen.

Steps:

1. **Setting.** In `settingsScreenPlayback*`, add "Profanity filter: Off / Mask text / Mask text + mute audio", plus padding in ms and a custom words list. Save it in profile storage like the other playback settings.
2. **Filter module** `js/core/player/profanityFilter.js`. It is pure and unit-tested like the existing `*.test.mjs` files. It provides:
   - `maskText(text)` to censor what is displayed.
   - `buildMuteRanges(cues)`. For each matching cue it estimates *where in the cue* the word falls: the character offset maps proportionally to time across `start..end`. It mutes `[t-pad, t+wordDur+pad]` instead of the whole line, and merges overlapping ranges.
3. **Hook into subtitle load.** After cues are parsed (HTML overlay path, ASS→VTT path, addon subtitles), it replaces the cue text with `maskText` and builds the mute ranges. If the user has subtitles turned *off*, it still loads the best English track hidden, just for timing.
4. **Mute scheduler.** It uses the same "sleep until next boundary" approach as the cue index. It also listens for `timeupdate`/`seeking`.
   - webOS / HTML5: `video.muted = true/false`. It must not fight `webosExactSeek.js`, which already toggles `muted`, so it should use a single "mute owner" flag.
   - Tizen AVPlay: `tizen.tvaudiocontrol.setMute(bool)`. This needs the `http://tizen.org/privilege/tv.audio` privilege in `config.xml`. A fallback is `webapis.avplay.setVolume`/a ducking approach if that is unavailable.
   - Always unmute on pause, seek, stream change and player exit.
5. **Test.** Unit tests for matching and range math. Then a manual test in a browser build, and on the TV with a known TV-MA episode.
6. **Ship.**
   - Build the `.wgt`/`.ipk` (`npm run package:tizen` / `package:webos`) and install it with the official Nuvio TV Installer's **Custom Installation** mode, which accepts a local package.
   - Open a PR upstream that references #2798, so everyone gets it and the fork isn't needed long-term.

## Known limits

- Muting relies on subtitle timing. It will sometimes clip a neighbouring word or let a fast syllable through. Proportional word placement plus about 150 ms padding is the usual compromise; Kodi's addon has the same limitation.
- If subtitles are out of sync with the stream, the mutes will be too. Nuvio's subtitle offset/autosync setting should shift the ranges too.
- Getting word-accurate timing would need speech recognition (e.g. Whisper word timestamps) on a server, as an advanced option for the addon's `/mute` endpoint. That is too heavy to run on the TV.

## Suggested order

1. Part 2 steps 1–4 on webOS/HTML5 first, since it is the simplest mute path.
2. Tizen AVPlay mute.
3. The Part 1 addon, if text masking is wanted without the fork, or as the source for Whisper-based mute ranges.
4. The upstream PR.
