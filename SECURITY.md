# Security Policy

## Supported versions

Only the latest published GitHub Release is supported with security fixes. Files from pull requests, the default branch, forks, mirrors or older releases are not supported distribution artifacts.

| Version | Supported |
| --- | --- |
| 4.1.1 (latest) | Yes |
| 4.1.0 source tag | No |
| Every other version | No |

## Reporting a vulnerability

Please use [GitHub Private Vulnerability Reporting](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/security/advisories/new). Do not open a public issue for a suspected vulnerability and do not publish a proof of concept before a coordinated fix is available.

Include, when relevant:

- Release version and SHA-256 values of both BAT files.
- Windows edition/build, display language, adapter model and driver version.
- Reproduction steps, observed effect and the expected safe behavior.
- Whether the emergency restore completed.

Redact SSIDs, usernames, IP addresses, full device instance IDs and unreviewed logs. `last-result.txt` may contain the SSID and adapter name.

The maintainer aims to acknowledge a complete report within five working days and provide an initial assessment within ten working days. This is a target, not a service-level agreement.

## Security-relevant issues

Examples include:

- Command, path, module, CLR profiler or environment injection across UAC.
- Modification of the wrong adapter, driver property or WMI instance.
- Rollback overwriting a value changed later by the user or another program.
- ProgramData state, ACL or reparse-point behavior enabling privilege escalation or arbitrary file writes.
- Mismatch between source, release artifacts, the paired restore hash or published checksums.
- Bypassing the metered-network gate and causing unexpected large transfers.
- Undisclosed transmission of local network or device information.

The following are normally compatibility or support issues rather than vulnerabilities: an adapter without a recognizable preferred-band option, continued use of 2.4 GHz, no speed improvement, UAC refusal, or an enterprise policy blocking PowerShell.

## Security boundary

The project does not claim to resist an already compromised administrator/SYSTEM account, kernel, driver, firmware or Windows installation. SHA-256 detects changed bytes when compared against an independently trusted value; it does not provide a publisher signature. See [the threat model](docs/THREAT_MODEL.md) for details.
