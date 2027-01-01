<div align="center">

# Kindle Fetch

**Find a book. Bring it to your reader. Keep reading.**

A Z-Library-only plugin for KOReader, with direct downloads and native networking fixes for Android readers and background uploads to your BookOrbit library.

[![Checks](https://github.com/seshakiran/kindlefetch.koplugin/actions/workflows/checks.yml/badge.svg)](https://github.com/seshakiran/kindlefetch.koplugin/actions/workflows/checks.yml)
![Version](https://img.shields.io/badge/version-0.10.3-blue)
![KOReader](https://img.shields.io/badge/reader-KOReader-333333)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[Install](#install) · [Use](#use) · [BookOrbit dashboard search](#search-and-import-from-bookorbits-dashboard) · [Automatic uploads](#send-books-to-bookorbit) · [Troubleshooting](#troubleshooting) · [BookOrbit roadmap](docs/BOOKORBIT_ROADMAP.md)

</div>

## Install and update through the community App Store

In [KOReader App Store](https://github.com/omer-faruq/appstore.koplugin), open **Tools → App Store → Plugins**, refresh the catalogue, and search for **Kindle Fetch** or filter by owner **seshakiran**. Select **seshakiran/kindlefetch.koplugin** and choose **Install**, then fully restart KOReader. If the entry is missing from a cached catalogue, use **Plugins → ⚙ → Install plugin from URL** and enter `https://github.com/seshakiran/kindlefetch.koplugin`.

For updates, open **App Store → Check plugin updates** and select this plugin. For a manually installed copy, use **Match with URL** once to associate it with the repository above. Update the existing installation and restart KOReader; do not create a second plugin folder. Release assets and repository archives both identify the same runtime folder, `kindlefetch.koplugin`.

Kindle Fetch 0.10.1 and earlier did not expose a version in `_meta.lua`. If an older manual installation is not flagged for update after matching, select the current release explicitly or **Reinstall** once; version tracking works from 0.10.2 onward.

BookOrbit is optional and needs its own configured server/account. Updating the plugin retains settings and the BookOrbit upload queue outside the plugin folder. Login renewal remains automatic while KOReader is running and connected; use books you are authorized to download.


## What works today

| Feature | Current behavior |
| --- | --- |
| One source | Searches **[z-library.sk](https://z-library.sk/)**. The Sites menu explicitly says **Z-Library**. |
| Account access | Sign in from the plugin and use the account's download access. |
| Search | Search by text, including author names; apply available language and file-format filters. |
| BookOrbit dashboard search | The optional BookOrbit 2.0.0 reader patch (also available for 1.5.5) adds **Search Z-Library** beside **Search library**, using Kindle Fetch 0.10.0+ to import into BookOrbit before opening. |
| Direct downloads | Fetch a selected book's download link and save the file to the configured reader folder. |
| Native networking | DNS-over-HTTPS support works through KOReader's HTTP client, including devices without `curl`. |
| Connection recovery | A native search interrupted by a connection-abort error gets one retry with refreshed DNS and a fresh request. |
| Diagnostics | Save a report to help investigate DNS, HTTP-client, and connection failures. |
| BookOrbit uploads | Sign in to your BookOrbit website account, select a library, and upload completed downloads in the background. Existing local books can also be sent manually. |

Other providers are no longer registered or offered in search. Some unused provider modules remain from upstream; they are not active sources. Old saved “All” selections resolve to Z-Library only.

| Start here | What happens | When the book opens |
|---|---|---|
| **BookOrbit → Search Z-Library** | Fetch to reader staging → upload to BookOrbit → link the local copy | After BookOrbit confirms the import; later opens reuse the same copy |
| **Kindle Fetch → Search** | Save to your normal download folder; upload in the background if your auto-upload setting is on | Through the regular local reading flow |

```mermaid
flowchart TD
    BO[BookOrbit: Search Z-Library] --> S[Fetch to reader staging]
    S --> U[Upload to BookOrbit]
    U --> C[Confirm import and link local copy]
    C --> O[Open in KOReader]
    KF[Kindle Fetch: Search] --> L[Save in normal download folder]
    L --> R[Read locally]
    L --> Q[Upload if auto-upload is enabled]
```

## Install

Requires an existing KOReader installation and an internet connection. This branch was developed and deployed on a **Viwoods AiPaper Mini running Android**. Other KOReader devices have not been verified with this fork.

1. Clone this repository and build the source-only installation package:

   ```sh
   git clone https://github.com/seshakiran/kindlefetch.koplugin.git
   cd kindlefetch.koplugin
   python3 scripts/package.py
   ```

2. Extract `dist/kindlefetch.koplugin.zip`. Copy its `kindlefetch.koplugin` folder into your device's `koreader/plugins/` directory.
3. Confirm the resulting path is `koreader/plugins/kindlefetch.koplugin/main.lua`, with no extra enclosing folder.
4. Fully restart KOReader, then open **Kindle Fetch** from its menu.

**Transferring with OpenMTP:** wake and unlock the reader, connect USB, and explicitly select **File Transfer / MTP** on the device. Refresh OpenMTP, copy the plugin folder, and keep the reader awake until the transfer finishes. Quit KOReader before replacing its plugin files and restart afterward.

The plugin updater now points to this repository. It requires a GitHub Release tagged `v<version>` with an asset named `kindlefetch.koplugin.zip`; ordinary source commits do not become in-app updates. Build from source until a release is published.

## Use

1. Connect the reader to Wi-Fi and open Kindle Fetch.
2. Sign in to Z-Library through the plugin.
3. Enter a title or author name in the search box. Author names use the normal text search; there is no separate author-only filter.
4. Choose a result and download an available format into your configured download folder.
5. Open the downloaded file in KOReader.

Account limits and service availability still apply. Account identifiers and the session key are saved in the reader's local settings; keep device settings private. The login password is not persisted by the account code.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| “Could not resolve z-library.sk” | Check Wi-Fi and try **Encrypted DNS** in Kindle Fetch settings. Z-Library requests also enable DNS fallback. |
| “curl is not found” | Native HTTP and encrypted DNS support do not require curl. Confirm that this version is installed and KOReader was restarted. |
| TLS/SSL connection failed | Check the device clock, network, and VPN routing; try the same site in the reader's browser. Save diagnostics if it persists. |
| “Software caused connection abort” | Native search retries once. If both attempts fail, check network reachability and save diagnostics. |
| Works with Tailscale off | Compare the reader's DNS and routing with Tailscale enabled and disabled. Turning it off helped during development, but a search abort also occurred with it off. |
| OpenMTP cannot open storage | Unlock the reader, reselect USB File Transfer, reconnect, and refresh OpenMTP. |

Use **Kindle Fetch → Diagnostics → Save** after reproducing a problem. The report is saved as `kindlefetch-diagnostics.txt` in KOReader's data directory. Review reports before sharing; do not publish credentials, session keys, or personal search history.

Network recovery is bounded: the connection-abort retry applies to search, not login or file downloads. DNS fallback preserves the requested hostname and existing TLS configuration. It does not make an unreachable service reachable on every network.

## Development

```sh
# Lua and luac must be installed.
sh scripts/check.sh

# Build the installable ZIP; no accounts, diagnostics, or books are packaged.
python3 scripts/package.py
```

The regression suite uses mocked network and account dependencies. It covers native DNS bootstrap, DNS response validation and caching, timeout restoration, bounded search-abort recovery, optional curl DNS fallback, the fixed Z-Library source/account behavior, BookOrbit session rotation, multipart streaming, and upload queue failure/recovery behavior. CI runs syntax and regression checks on **Lua 5.1 and 5.4** and builds the plugin package.

Local live HTTP checks were also exercised during development. Those checks and the device deployment do not guarantee future Z-Library availability or API compatibility. See [CHANGELOG.md](CHANGELOG.md) for this fork's changes.

## Search and import from BookOrbit's dashboard

**October 25 update:** the companion patch now supports BookOrbit reader **2.0.0**, shipped with BookOrbit **v3.5.0**, including its new search panel. Install the complete new BookOrbit plugin when upgrading from 1.5.5, apply the matching guarded patch, and restart KOReader. The upload/import behavior is unchanged. The new version passed mocked integration checks and byte-verified installation.

**Confirmed working on the Viwoods AiPaper Mini — October 25, 2026:** after restarting KOReader, the user confirmed **“Both SimpleUI and import work.”** The tested setup is **SimpleUI 3.0.0 + BookOrbit reader plugin 2.0.0 with the Z-Library import patch + Kindle Fetch 0.10.0**. The test covered the SimpleUI home screen and a BookOrbit Z-Library import that uploads, opens, and reopens without a second download prompt. All **385 installed application files** had been read back and matched the prepared packages byte for byte.

The earlier October 20 result below refers to plugin 1.5.5.

**Verified on October 20, 2026:** the user confirmed on the originating Viwoods AiPaper Mini that the book uploads and opens, and opening it again does **not** show a second download prompt. Kindle Fetch **0.10.0** and the companion BookOrbit **1.5.5** catalog patch were installed; all **55** payload files matched the source on readback.

With Kindle Fetch **0.10.0+** and the updated BookOrbit reader **2.0.0** patch (or the supported **1.5.5** patch), tap the dashboard's search icon and enter a title or author:

- **Search library** searches the existing BookOrbit library, preserving its scope and recent searches.
- **Search Z-Library** finds books using Kindle Fetch's Z-Library account, filters, and networking fixes. Select a result and choose **Import into BookOrbit**.

The BookOrbit route is **fetch to staging → upload → confirm the server book ID → link the local reading copy → open**. It bypasses the regular local-folder/download prompt and does not offer Read before the import is confirmed. BookOrbit remembers the server book/file IDs and existing local path so later Open/Continue actions reuse that file instead of asking to download it again. Selecting an already completed or pending import reuses its recorded job rather than consuming another Z-Library download.

The server receives the file through its supported upload API; it does not fetch Z-Library URLs itself. Staging files are retained under `kindlefetch-imports` in KOReader's data directory as linked local reading copies and for retry/recovery. If a copy is later deleted, BookOrbit may legitimately need to download it again. Failed/uncertain imports retain their files and require review; they do not open early.

**Standalone Kindle Fetch keeps its regular local-download route and existing auto-upload setting.** Imports explicitly started from BookOrbit use the selected upload account/library even when standalone auto-upload is off. Both routes share the same upload queue, with one enqueue per completed transfer. The BookOrbit server address must match the upload destination before an import starts.

The [patch and upgrade guide](https://github.com/seshakiran/bookorbit-reading-stack/blob/main/docs/PLUGINS.md#search-z-library-from-the-bookorbit-dashboard) supports the reviewed unmodified BookOrbit plugin and the previous dashboard-search patch. Update **both** reader plugins and fully restart KOReader. A capability check disables the new action with an older Kindle Fetch. This changes the KOReader dashboard, not BookOrbit's web search. A future BookOrbit update may replace the catalog patch; reapply only against a supported version.

## Send books to BookOrbit

Open **Kindle Fetch → Settings → BookOrbit uploads**:

1. Choose **Account** and sign in with your **BookOrbit website username and password**. The server URL is filled from the installed BookOrbit plugin when available. Its sync username/key are separate credentials and cannot authorize file uploads.
2. Choose the destination book library.
3. Leave **Upload after download: On** to send new completed downloads automatically. Turn it off to stop automatic queueing/processing; manual uploads remain available.
4. Use **Send an existing book** to browse and queue a book already on the reader.

The upload runs in a subprocess and streams the local file. Originals stay on the reader. The menu shows waiting, uploading, sent, failed, and interrupted states. Waiting jobs resume on startup, wake, and network reconnection. Temporary failures **before** the file POST get up to three attempts with backoff. Interrupted file transfers are held for review because BookOrbit may already have accepted them; check the website before choosing **Retry interrupted uploads**.

### Working Tailscale setup

**Confirmed on the originating Viwoods AiPaper Mini on October 20, 2026:** a book downloaded through Kindle Fetch appeared automatically in BookOrbit after applying this setup:

1. Leave **Tailscale connected** on the reader and BookOrbit server.
2. Set the reader's Tailscale **Exit node** to **None**.
3. Turn off **Use Tailscale DNS** on the reader, if available.
4. Leave Kindle Fetch's **Encrypted DNS** enabled.
5. Keep **Upload after download: On**, with the BookOrbit account and destination library selected.

This lets Z-Library use the normal internet connection while BookOrbit remains reachable through the tailnet. Keep KOReader included in Tailscale: excluding the application also excludes its BookOrbit uploads. The confirmed BookOrbit connection uses a saved numeric tailnet address, so it does not depend on MagicDNS. If your server URL uses a tailnet hostname, check that it still resolves before disabling Tailscale DNS.

No VPN toggle or manual **Send** action was needed in the confirmed download → automatic upload test. This is a user-confirmed result on the original setup, not a guarantee for every VPN, network, or device. See Tailscale's [exit-node behavior](https://tailscale.com/docs/features/exit-nodes), [DNS preferences](https://tailscale.com/docs/features/client/manage-preferences), and [Android app split tunneling](https://tailscale.com/docs/features/client/android-app-split-tunneling).

If the server is unreachable, the local book remains available. Safe preflight failures get up to three attempts; after those fail, restore connectivity and use **Retry waiting/failed uploads**. The plugin does not turn Tailscale on or off.

### Storage and upload confirmation

BookOrbit's native access/refresh session is stored in `kindlefetch_bookorbit.json` in KOReader's settings directory, alongside the persistent queue. The password is not stored. Keep this file private. HTTPS addresses and private LAN/Tailscale HTTP addresses are supported. Upload credentials are never sent to Z-Library or forwarded across redirects.

**Automatic login renewal (0.10.1+):** with automatic uploads enabled, Kindle Fetch renews the native BookOrbit session about every six hours while KOReader is awake and connected, even if no books are waiting. Startup, wake and network reconnection also check whether renewal is due. Explicit BookOrbit imports renew when due even if standalone automatic uploads are off. It does not turn on Wi-Fi or Tailscale, and it does not store your password.

The **BookOrbit uploads** menu shows **Login renewal: Automatic**, **Waiting for connection/retry**, or **Sign in required**. Temporary connection/server failures retry with backoff. If the reader stays offline past the server's refresh-session lifetime, or the server revokes the session, sign in again through **Account**, select the library and retry waiting/failed uploads. Retained downloaded files are reused; interrupted uploads still require checking the server before retrying. Renewal keeps an active rolling session alive; it cannot restore credentials the server has already invalidated.

Successful uploads require the server to return a `bookId`; metadata extraction can continue afterward. Content hashes prevent repeat uploads already recorded by this reader for the same account/library. This is not a global duplicate search of the whole server. A server-side filename conflict is reported for review.

See the [BookOrbit integration notes and remaining roadmap](docs/BOOKORBIT_ROADMAP.md). The companion deployment project is [bookorbit-reading-stack](https://github.com/seshakiran/bookorbit-reading-stack).

## Credits & license

This fork builds on [william-spongberg/KindleFetch.koplugin](https://github.com/william-spongberg/KindleFetch.koplugin), itself derived from [justrals/KindleFetch](https://github.com/justrals/KindleFetch), and runs inside [KOReader](https://github.com/koreader/koreader).

Distributed under the [MIT license](LICENSE), preserving the upstream copyright notice.


## Related books preview

Kindle Fetch 0.10.3 adds a text-only recommendation list when paired with the
optional BookOrbit 2.7.2 detail-menu patch in the
[reading stack](https://github.com/seshakiran/bookorbit-reading-stack).
In BookOrbit, open a book's details, open the menu, and select **Related books**.
Confirm the lookup, select a recommendation, then choose **Find to import** to
use the existing search, import and open workflow. Catalog availability and ebook
format still need to be checked; Audible suggestions can describe audiobooks.

This uses the existing Kindle Fetch BookOrbit sign-in and the account's Discover
permission and enabled providers. The paired KOReader sync key alone cannot access
website discovery. It does not display the website's interactive graph. Discovery
makes only GET requests and does not rotate login tokens, change reading state,
retry parked jobs or automatically download recommendations. A stale login is
reported through the existing account UI. The matching update is prepared in
source; physical e-reader rendering and installation remain unverified.


The pending 0.10.3 companion also supports **Analyze connections with AI** in
that BookOrbit detail menu, after the server AI feature is installed and enabled.
It asks before sending catalog metadata to the configured model, displays
Closest/Unexpected reasons as AI interpretations, and offers **View in BookOrbit**
for owned records or **Find to import** for external records. AI analysis uses the
new explicit POST endpoint and the server's spending ledger; it does not touch
reading progress, annotations or parked uploads. No e-reader installation has
been performed yet.
