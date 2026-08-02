# Threat Model

## Assets and trust boundaries

The protected assets are administrator execution, network-adapter settings, the ability to recover the last successful change, the integrity of release bytes and locally stored transaction records. Trust boundaries exist at download, BAT parsing, CLR startup, UAC elevation, adapter identification, state persistence, driver writes and network sampling.

## In-scope threats

| Threat | Control | Residual risk |
| --- | --- | --- |
| Release files are mixed or modified | Fixed optimizer hash in the restore artifact, release manifest and published checksums | Checksums do not authenticate an attacker-controlled download page |
| Hostile inherited environment reaches an elevated managed process | Pre-CLR variable clearing, unknown-prefix rejection, native paths, `/d /e:on /v:off`, no profile/autoload and trusted environment reconstruction | An already privileged attacker is outside scope |
| Optimizer is replaced during UAC | Elevated runner verifies and executes the same captured bytes | This is not a publisher digital signature |
| Wrong adapter or property is modified | Default-path, physical-media, GUID, SSID, PnP ID, driver-version and unique-enum checks | A defective or malicious driver can misreport state |
| Crash occurs between writes | Durable state and `Attempted` flags precede writes; pending state is resolved first on the next run | Severe driver failure may still require a reboot or manual repair |
| Rollback overwrites a later user/program change | Compare-and-swap old/new/third-value rules | Recovery deliberately refuses ambiguous third values |
| Transaction state redirects an elevated write | Protected ACL, reparse rejection, bounded files and strict schema/identity validation | Administrators and SYSTEM can alter protected state |
| Speed test consumes metered data or uses another path | Windows cost/roaming gate, bounded 32 MiB sample, adapter byte counters and adapter/SSID revalidation | A connection can become metered during a sample; Cloudflare sees normal request metadata |

## Explicit non-goals

The project does not defend against:

- A compromised Windows kernel, administrator/SYSTEM account, driver or firmware.
- Malicious replacement of both a release and every checksum source the user trusts.
- Enterprise WDAC, AppLocker, constrained-language or group-policy restrictions.
- Router configuration, radio interference, weak signal, ISP congestion or hardware limitations.
- Guaranteed 5 GHz association, uninterrupted networking or guaranteed throughput improvement.

## Security claims

A passing CI run means the committed bytes satisfy documented parsing, environment, transaction, mock and reproducibility checks. It does not prove the absence of defects and does not substitute for testing a specific physical adapter and driver.
