# Nuvio TV profanity filter

An optional profanity filter for the official [Nuvio TV](https://github.com/NuvioMedia/NuvioTVSmart) app on **Samsung (Tizen)** and **LG (webOS)** TVs. It uses the subtitles of what you are watching to **mute the audio around swear words** and **censor them in the subtitles** (`****`, `[bleep]`, family-friendly words, or removed).

- **Off by default.** Turn it on in **Settings → Playback → Profanity Filter**, then switch it on per show (details page or the player's Audio menu), or automatically for TV-MA titles.
- **Same app.** Same app ID, accounts and sync as the official Nuvio TV, plus the filter.

## Install

1. Download the latest release: `NuvioTV-Tizen-<version>-profanity-filter.wgt` for Samsung, or `NuvioTV-webOS-<version>-profanity-filter.ipk` for LG.
2. In the official [Nuvio TV Installer](https://github.com/NuvioMedia/NuvioTVSmart-Installer), choose **Custom Installation → Samsung or LG → Browse** and pick the file.

## What's here

| Path | What it is |
|---|---|
| [`tv-app/`](tv-app/README.md) | The filter as a patch on a Nuvio TV release, the build script (`tv-app/build.sh tizen\|webos\|all`), and how the filter works. |
| [`tv-app/upstream-pr/`](tv-app/upstream-pr/README.md) | The same change as a ready-to-submit pull request for NuvioMedia/NuvioTVSmart. |
| [`docs/upstreaming-plan.md`](docs/upstreaming-plan.md) | The plan for getting the filter into official Nuvio. |
| [`docs/profanity-filter-plan.md`](docs/profanity-filter-plan.md) | The original design notes. |

The workflow in `.github/workflows/tv-app.yml` builds both packages and publishes them as a release on every push to `main`.

## License

GPL-3.0, the same as Nuvio TV. See [LICENSE](LICENSE).
