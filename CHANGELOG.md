# Changelog

All notable changes to Reel. Versions follow [semantic versioning](https://semver.org): bug-fix releases bump the last number (1.1.1), new features the middle (1.2.0).

## [Unreleased]

## [1.4.3] - 2026-12-16

### Fixed
- Safari's Full Disk Access note now shows only when access is denied.

## [1.4.2] - 2026-12-16

### Changed
- Reel has a new look across the window, Settings, Library, Subscriptions, download rows, What's New and the menu bar panel: a flat cream (light) or charcoal (dark) canvas with frosted glass sheets and quiet tiles on top.

## [1.4.1] - 2026-11-22

### Security
- Reel now installs FFmpeg, Deno and uv only if they're signed by their publishers, so a tampered download is refused instead of run.
- Links sent through `reel://` (from web pages, the bookmarklet or scripts) are refused when they name this Mac or a local network directly: `localhost`, private and link-local addresses (IPv4 and IPv6, including disguised forms like `0x7f.1`), single-word hosts like `router`, and names ending in `.local`, `.lan` or `.internal`. A public name that resolves to a local address, or a redirect, is not caught.

### Changed
- The menu bar panel, What's New and Settings now match the new look: the same cream or charcoal canvas, with quieter controls.

## [1.4.0] - 2026-11-21

### Changed
- **A fresh look.** The window is one calm, matte surface (cream in light mode, charcoal in dark) with the link field, video cards and lists floating on it as glass panels. The Library's site filter is now a row of buttons, and row actions are quieter.
- **A new app icon** to match: a cream tile with a charcoal download arrow, switching to charcoal with a cream arrow in dark mode.

### Fixed
- Downloading a video you already have at another quality now saves a second copy, named by quality (for example "Title (4K)"), instead of being skipped as already downloaded.

## [1.3.0] - 2026-11-04

### Added
- **A folder menu on every subscription**, so one can save to Downloads and another to iCloud Drive. The menu at the top sets the default for subscriptions you haven't changed.
- **Earlier downloads join the Library.** When Reel checks a subscription's folder, videos it finds there (by "Where from", embedded details, video ID or matching title, so downloads from other apps count too) are added to the Library and not downloaded again.
- **Show in Finder and Move to Trash buttons** on every Library item, so you never have to hunt for a file. Moving to the Trash also removes it from the Library.
- Launch option `--folder <path>` saves downloads to a chosen folder.

### Changed
- Subscription folders in iCloud Drive are checked without downloading iCloud-only videos back to this Mac, and busy folders like Downloads are no longer re-read in full on every check.
- Downloading a video into the same folder again replaces its earlier Library entry.

## [1.2.0] - 2026-11-04

### Added
- **What's New** after each update: the first time you open a new version, Reel shows what changed (also in Help › What's New in Reel).
- **A folder for each subscription.** Choose where a channel or playlist saves. Before downloading, Reel checks that folder, including videos you moved there yourself, so nothing is downloaded twice.
- **Download Existing** for subscriptions: grab the videos that were already in a channel or playlist when you subscribed. When subscribing you can also choose "Plus everything already there".
- Downloaded files remember where they came from (Finder's "Where from"), even after you move or rename them.

### Changed
- Subscriptions explain what they're doing: "waiting for new videos" instead of "0 downloaded", and a note on what happens to videos already there.

### Fixed
- Subscribed playlists only looked at their first 30 videos, so videos added to the end of a long playlist were missed.

## [1.1.0] - 2026-11-04

### Added
- **Automatic updates.** Reel checks for new versions daily and shows what's new before installing; updates are verified with a signing key. (People on 1.0 need to download this version once by hand.)
- **Downloads survive quitting.** The list is saved; unfinished downloads continue next time Reel opens, from where they stopped.
- **Library** (⌘2): everything you've downloaded, searchable and filterable by site, with Open Original Page and Download Again.
- **Duplicate detection** across link variants (youtu.be, Shorts, share-tracking parameters); playlists untick videos you already have.
- **Subscriptions** (⌘3): follow a YouTube channel or playlist and new uploads download automatically.
- **4K that plays in QuickTime:** in compatible mode, Reel downloads YouTube's real 4K and converts it to HEVC with your Mac's video encoder.
- **Clip trimming:** download just part of a video (Trim on the preview card, or `--clip 1:20-3:45`).
- **Speed limit, download schedule**, and automatic waiting on Personal Hotspot or Low Data Mode.
- **Geo-blocked videos** now say where they *are* available, and a proxy setting is available.
- **Add to Photos / Add to Music** after downloading.
- Sign-in can be used for any site you choose, including age-restricted YouTube.
- Photo posts show "Saving 3 of 8…"; TikTok photos get readable names.
- Pause All / Resume All, View and Downloads menus, Support tab (Ko-fi and GitHub Sponsors).
- **Send links from anywhere:** a Share menu extension, a Safari toolbar button, a "Download with Reel" Shortcuts action, a Services menu item, a bookmarklet and `reel://download?url=` links.
- Launch options `--quality` (e.g. `1080p`, `4k`, `audio`) and `--clip`.

### Changed
- **New app icon**: a pink-to-indigo tile with a download arrow and play button, with a black arrow in dark mode and a tinted version for tinted icons.
- Reel only checks *whether* a link was copied (no macOS paste warnings) and reads it when you click.
- yt-dlp now runs from Reel's private Python environment: each step starts ~20× faster.
- Builds are signed with a stable identity, so macOS remembers Reel's permissions across updates.

### Fixed
- Release builds can be signed with Developer ID and notarized automatically, so the DMG opens without the "cannot verify" warning.
- Clip downloads and some streaming formats failed because FFmpeg couldn't verify HTTPS certificates.
- A rare crash at launch when the window and the menu bar panel checked the clipboard at the same time.
- Menu bar panel corners and its cut-off header; the panel now works over full-screen apps.

## [1.0.0] - 2026-11-03

First release: native SwiftUI downloader for YouTube, Instagram, TikTok and 1,000+ sites, with a menu bar drop target, multi-connection accelerator, previews, playlists, QuickTime-compatible files, and self-updating download tools.
