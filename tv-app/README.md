# Nuvio TV with a profanity filter (Samsung Tizen and LG webOS)

This folder builds the official [Nuvio TV](https://github.com/NuvioMedia/NuvioTVSmart) app for Samsung (Tizen) and LG (webOS) TVs with one addition: a **profanity filter** that mutes swear words and censors them in the subtitles. It is the same app (same app ID, same accounts and sync) plus the filter. No such filter existed for Nuvio. The only related item is the open feature request [NuvioTV#2798](https://github.com/NuvioMedia/NuvioTV/issues/2798).

## Getting the TV app

- **Download**: the Samsung `.wgt` and the LG `.ipk` are attached to the `tv-<version>-profanity-filter` release of this repo, and to every run of the "Build Nuvio TV (Tizen + webOS, profanity filter)" workflow (artifact `NuvioTV-profanity-filter`).
- **Build it yourself**: `tv-app/build.sh [tizen|webos|all]` (needs git, Node 20+, npm, curl, unzip, ar, tar). The packages end up in `tv-app/out/`.

Install with the Nuvio TV Installer: **Custom Installation → Samsung or LG → Browse → the package**. The installer signs it for your TV, as it does for official builds.

## How the filter works

It reads the subtitles of what you are watching. Subtitles carry the words and when they are on screen, so the filter can act on a word before it is spoken.

- **Mute**: the audio is muted around each filtered word (or the whole subtitle line, if you prefer). Subtitles carry no per-word timing, so the word's position inside the line is estimated and padded. This is the same approach as Kodi's *Mute Profanity* add-on, refined with the per-word muting idea from *vulgarr*.
- **Censor**: subtitles show `****`, `[bleep]`, family-friendly words ("freaking", "shoot"), or drop the word, like the *Advanced Profanity Filter* browser extension. The first letter is hidden by default so the word cannot be guessed; turn on **Show first letter** for `f***`.
- **Word lists**: strong language, slurs, mild language (damn, hell, ass) and religious exclamations ("oh my God") can each be turned on or off, like *Clean Media Player*. You can add your own words (`frak*` wildcards work) and an allow list (for example a character named Dick).
- **Subtitles off?** The filter quietly loads an English add-on subtitle just for timing, so muting still works while nothing is shown on screen.
- **Where the sound is cut**: on Samsung's native player (AVPlay, used for most MKV/MP4 streams) there is no per-app volume, so the TV's own mute is used briefly. The app now asks for the `tv.audio` permission. If the TV ignores the mute, the volume is set to 0 and restored. On LG webOS, and on Samsung for HLS/DASH streams, the app's own video volume is used. If you muted the TV yourself, the filter leaves it muted.
- **Every subtitle path**: add-on subtitles, embedded text subtitles, styled ASS/SSA subtitles, and subtitles drawn by the TV itself (native text tracks on LG, and HLS/DASH subtitles on both) are all censored and used for muting.

## When it is on

- **Off by default.** Until you turn it on in **Settings → Playback → Profanity Filter**, the app behaves exactly like the official one: no extra buttons, no rating lookups, subtitles untouched.
- Once on, **nothing is filtered until you switch a title on**: use the **mute button on its details page** (next to Add to Library) or **Profanity filter: On/Off** in the player's **Audio** menu. The choice is per show, so it applies to every episode.
- To filter automatically instead, set **Filter titles** to *Titles with mature ratings* (TV-MA by default; R, NC-17, TV-14 and PG-13 can be added; the rating comes from the title's metadata or TMDB) or *All titles*.
- The same settings group has the per-title list, censor style (first letter hidden unless you turn on **Show first letter**), word lists, mute length and padding, and the "Filtered" badge shown while the audio is muted.
- If you used an earlier build, your filter stays on with the settings you had.

## Updating to a new Nuvio version

`UPSTREAM_TAG` pins the Nuvio TV release the patch is applied to. To move to a newer release, change the tag. If `git apply` fails, rebase the patch: check out the new tag, apply the patch with `git apply --3way`, fix any conflicts, commit, and write it back with `git format-patch -1 --stdout > tv-app/patches/0001-profanity-filter.patch`.

The build copies `nuvio.env.js` (backend, login, TMDB and Trakt settings) from the official `.wgt` (or `.ipk`) of the same version, so sign-in and sync keep working. If that download fails, the build still finishes, but those features will not work.

## Limits

- Muting is only as good as the subtitle timing. If the subtitles are out of sync, fix that with the subtitle delay or Auto Sync. Word muting is an estimate; switch to "Whole subtitle line" if words slip through.
- Image-based subtitles (VobSub/PGS) contain no text, so they cannot be filtered. The hidden English add-on subtitle is used for muting instead.
- A speech-recognition mode (exact word timing without subtitles) is a possible later step and is not included yet.
