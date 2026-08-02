# Windows 5GHz WiFi Safe Optimizer

[简体中文](README.md) | [English](README.en.md)

[![Offline safety QA](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/actions/workflows/ci.yml/badge.svg)](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/LeiQingliang/windows-wifi-5ghz-optimizer)](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A self-elevating Windows 10/11 utility that safely identifies the physical WiFi adapter carrying the current Internet path, sets a uniquely recognized driver-provided preferred-band value to prefer 5 GHz, disables adapter power-off only where that operation is safely supported, and reports before/after connection and short-download results.

It is not a “gigabit speed hack.” Preferred 5 GHz is a driver hint, not a forced-band command, and it cannot repair router, signal, interference, ISP, hardware or protocol bottlenecks.

## Download and run

Download the versioned ZIP only from [Releases](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/latest). Extract it without renaming the two BAT files or mixing files from different versions.

1. Connect the WiFi you intend to optimize and temporarily disconnect Ethernet and VPN connections.
2. Double-click `WiFi_5GHz_OneClick_Optimizer.bat` and approve the UAC prompt.
3. Wait for the temporary WiFi reconnection and final result dialog. Do not close the window or power off the computer during the operation.

No Device Manager interaction is required. The result dialog reports the preferred-band setting, power setting, current band, link rate, short download rate and same-SSID before/after change.

## What it does

- Selects only the connected physical WiFi adapter associated with Windows' current Internet path.
- Binds writes to interface GUID, SSID, PnP identity and driver version, with repeated checks around writes.
- Accepts only a unique driver enum that clearly means a 5 GHz preference; otherwise it skips the setting.
- Disables “Allow the computer to turn off this device” only on traditional-sleep systems with one exact, verifiable WMI instance.
- Persists recovery state before a write, safely restarts the adapter, waits for the original SSID and verifies written values.
- Uses transaction-aware compare-and-swap rollback and refuses to overwrite a later third-party value.
- Attempts bounded download samples only when Windows reports an unrestricted connection and the path remains the target WiFi.

## What it does not do

- It does not change global TCP, DNS, router, policy or unrelated registry settings.
- It does not remove/install drivers or create services, scheduled tasks, startup entries or background agents.
- It does not permanently modify firewall/security software, WDAC, AppLocker or machine/user PowerShell execution policy. Its launchers use process-scoped `ExecutionPolicy Bypass` for this run; that does not bypass WDAC, AppLocker, constrained-language mode or enterprise policy.
- It has no telemetry. The optional Cloudflare speed sample is its only intentional network access.
- It does not guess private OEM values or promise universal adapter support or a speed increase.

## Why safe refusal matters

| Risk | Control |
| --- | --- |
| Wrong adapter | Default route, physical media, GUID, `netsh`, SSID, PnP ID and driver-version binding |
| Inconsistent OEM enums | Accept a unique, explainable 5 GHz preference only |
| File replacement during UAC | Elevated runner verifies and executes the same captured bytes |
| PowerShell/.NET environment injection | Two-stage cleanup, native paths and pinned module root |
| Crash or power loss | Write-ahead transaction and `Attempted` markers; pending recovery runs first |
| Rollback overwrites a later setting | Only old/no-op or this transaction's new-to-old transition is allowed |
| Mismatched recovery file | Restore BAT pins the exact optimizer SHA-256 |

See [Architecture](docs/ARCHITECTURE.md) and [Threat model](docs/THREAT_MODEL.md).

## Emergency restore

Keep both BAT files from the same Release, with original names in one directory, then double-click `WiFi_5GHz_Emergency_Restore.bat`.

Restore consumes only the latest successful optimization record and will not repeatedly overwrite settings. If an operation was interrupted, use the same Release again before upgrading. See the [Recovery guide](docs/RECOVERY.md).

## Power management and Modern Standby

The power setting is deliberately skipped on Modern Standby. That is a safety decision: applying legacy WMI/registry behavior to this device model can cause power or device problems. Traditional-sleep devices are modified only when one WMI instance, its old value and its written result can all be confirmed.

## Speed samples and privacy

- Sampling is attempted only after a safe change and only on a Windows-reported unrestricted, non-roaming connection.
- Each before/after sample is capped at 32 MiB, approximately 64 MiB combined.
- The same adapter and SSID are revalidated, and adapter receive counters confirm the traffic path.
- The endpoint is `https://speed.cloudflare.com`; Cloudflare receives normal source-IP and request metadata.
- `%ProgramData%\WiFi5GOptimizerSafeV41\last-result.txt` may contain the SSID and adapter name. Redact it before sharing.

The short result is affected by server, route, radio and instantaneous load. It is a local comparison, not an ISP line-rate measurement.

## Compatibility boundary

The design target is ordinary Windows 10/11 desktop systems with Windows PowerShell 5.1. Actual modification depends on the adapter driver exposing a safely recognizable property.

Windows S mode, ARM64, unusual LTSC configurations, end-of-life Windows builds, WDAC/AppLocker/constrained-language environments, some USB/virtual adapters and unknown OEM localizations have not received sufficient physical-device testing. Uncertainty results in a safe skip. See [Compatibility](docs/COMPATIBILITY.md).

Hosted CI runs on Windows Server 2022/2025. It validates parsing, bootstrap, driver simulations, transaction rollback and exact-byte contracts; it is not physical Windows 10/11 WiFi coverage.

## Verify downloads

Open PowerShell in the directory containing the BAT files:

```powershell
Get-FileHash .\WiFi_5GHz_OneClick_Optimizer.bat -Algorithm SHA256
Get-FileHash .\WiFi_5GHz_Emergency_Restore.bat -Algorithm SHA256
```

Official `v4.1.1` hashes:

```text
AA49F19C12F71CAE92A016BEA0E390519F107FAC7E1679EBCB487BB5592135A1 *WiFi_5GHz_OneClick_Optimizer.bat
09BAECC2010972F5D6D73F8689F85807A77C1BB8981AB7B604E40B5A8FC477A9 *WiFi_5GHz_Emergency_Restore.bat
```

Also compare with `SHA256SUMS.txt` from the same Release; use `RELEASE-ASSETS-SHA256.txt` for the ZIP and every payload asset. Official versions use GitHub immutable Releases; with GitHub CLI installed, run `gh release verify v4.1.1 -R LeiQingliang/windows-wifi-5ghz-optimizer` to verify the release attestation. The BAT files are not currently publisher-signed. A hash detects changed bytes, but it helps authenticate origin only when obtained independently from a trusted page or immutable-release attestation.

## FAQ

### Why does Windows still choose 2.4 GHz?

“Preferred” is not “5 GHz only.” The driver may still select 2.4 GHz when compatible 5 GHz service is unavailable or weak. Check the router's 5 GHz SSID, distance, channel and client capabilities.

### Why was the power setting skipped?

The usual reason is Modern Standby or an ambiguous WMI mapping. The project intentionally avoids an unverified registry fallback.

### Why is there no download result?

Sampling is skipped when no safe setting changed, the connection is metered/roaming, the default path is not the target WiFi, the SSID changes, or the traffic path cannot be verified.

### Is a Windows warning expected?

Changing driver settings requires administrator rights, so UAC is expected. The BAT files are not code-signed; download from Releases and verify SHA-256 instead of using repackaged copies.

## Development and verification

Human-readable source is under `src`; generated release bytes are under `dist`. Run the complete offline gate with Windows PowerShell 5.1:

```powershell
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Release.ps1
```

The gate deterministically rebuilds both BAT files and checks PowerShell 5.1 ASTs, CRLF/no BOM, CMD length, fixed-hash restore, elevated runner integrity, hostile-environment negative controls, OEM mappings, transaction rollback, restart failure and metered-network gating. CI never executes a release BAT, elevates, changes/restarts an adapter or downloads a speed sample.

See [Contributing](CONTRIBUTING.md), [Security](SECURITY.md), [Support](SUPPORT.md) and [Releasing](docs/RELEASING.md).

## License and disclaimer

Released under the [MIT License](LICENSE), without warranty. This administrator utility modifies driver-exposed network-adapter settings and may temporarily disconnect WiFi. The project does not guarantee performance, band selection, compatibility or zero risk and is not affiliated with Microsoft, adapter vendors, internet service providers or Cloudflare.
