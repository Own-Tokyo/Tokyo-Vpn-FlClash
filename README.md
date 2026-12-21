# Tokyo Vpn

A free, open-source proxy client for Android and Windows (Clash-compatible profiles), built on [FlClash](https://github.com/concord-net/FlClash) with a dark Tokyo-night look.

> **This is a fork, not the official FlClash app.** See [NOTICE](NOTICE). Licence: GPL-3.0 ([LICENSE](LICENSE)).

- Channel: [@TokyoVpns](https://t.me/TokyoVpns)
- Source: https://github.com/Own-Tokyo/Tokyo-Vpn-FlClash
- [PRIVACY.md](PRIVACY.md) · [TERMS.md](TERMS.md)

## Build

Builds run on GitHub Actions. Step by step in Persian: [GUIDE_FA.md](GUIDE_FA.md).

| Workflow | What it does |
| --- | --- |
| `Android test APK (no key)` | Builds APKs signed with the debug key. No secrets needed. |
| `Android release (signed)` | Builds APKs signed with your key from the secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. A `v*` tag also creates a release. |
| `Windows build (installer and zip)` / `Windows release` | Builds the Windows installer (.exe) and a portable zip. Not code-signed. |
| `Core watch (weekly)` | Opens an issue when the copied upstream sources (`tools/cores.txt`) have new commits. |

The build compiles a Rust core and a Go library, so it is slow (30 to 60 minutes) and heavy. Run scripts with `bash tools/<name>.sh`.
The app has no in-app self-update: new versions are installed from the releases page.

## Credits

[FlClash](https://github.com/concord-net/FlClash), [Concord](https://github.com/concord-net/concord) and [prism_ui](https://github.com/chen08209/prism_ui) by chen08209 and contributors. Thank you.

---

## فارسی

Tokyo Vpn یک کلاینت پروکسی متن‌باز برای اندروید است که از روی پروژه‌ی [FlClash](https://github.com/concord-net/FlClash) ساخته شده. **این نسخه‌ی رسمی FlClash نیست** و فورک با مجوز GPL-3.0 است. راهنمای ساخت در [GUIDE_FA.md](GUIDE_FA.md) است.
