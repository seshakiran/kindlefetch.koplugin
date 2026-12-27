# Kindle Fetch 0.10.2

Current documentation for `main` at `ed194b0`. This update explains existing behavior; it does not change plugin code, release assets or version numbers.

Version 0.10.2 adds marketplace metadata and reliable version tracking. It retains 0.10.1's automatic BookOrbit upload-session renewal while KOReader is awake and connected, plus the explicit import-before-open workflow from 0.10.0.

- Standalone downloads stay local; upload behavior follows your configured BookOrbit upload setting.
- In the patched BookOrbit dashboard, search, select a result and choose **Import into BookOrbit**. The plugin uploads, records the server identity, then opens the existing local copy. Pending or uncertain transfers are retained for review.
- Definitively expired or revoked sessions still need sign-in. Transient network/server failures remain retryable; renewal cannot run while the reader is asleep or offline.
- With BookOrbit server 3.13.0, use the separately maintained [reader search repair](https://github.com/seshakiran/bookorbit-reading-stack/blob/main/docs/PLUGINS.md#restore-search-after-bookorbit-3130). This server-side plugin repair is not included in the Kindle Fetch ZIP.

Match the marketplace entry to `seshakiran/kindlefetch.koplugin`. Older installations without metadata versions may need an explicit reinstall once. Preserve upload records and settings.

See [README](README.md) for setup and the existing changelog, where available, for historical changes. Original author credits and licenses remain applicable.
