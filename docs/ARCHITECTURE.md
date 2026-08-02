# Architecture

The project ships two generated BAT artifacts backed by human-readable PowerShell and bootstrap templates.

```mermaid
flowchart TD
    S[Human-readable source] --> B[Deterministic Build-Release.ps1]
    B --> M[Optimizer BAT]
    M --> H[SHA-256 of exact optimizer bytes]
    H --> R[Emergency restore BAT bound to optimizer hash]
    M --> Q[Offline safety QA]
    R --> Q
    Q --> P[Paired GitHub Release]
```

## Runtime layers

1. **BAT bootstrap** clears known CLR/AppDomain injection variables before the first managed process, rejects unknown dangerous prefixes, derives native Windows paths from `%__APPDIR__%`, disables delayed expansion and reconstructs a trusted system environment.
2. **Outer PowerShell launcher** reads and hashes the BAT, constructs an encoded elevated runner, and asks native `cmd.exe` to start it with `/d /e:on /v:off`.
3. **Elevated runner** rereads the BAT once, verifies the expected SHA-256, strictly decodes UTF-8 and executes the payload extracted from a unique marker in those same bytes.
4. **Payload** imports only absolute Windows module manifests, identifies the current physical WiFi path, plans reversible changes, writes a transaction record, applies confirmed settings, safely restarts the adapter and verifies the result.
5. **Emergency restore** verifies the exact paired optimizer hash and invokes the same audited payload in a fixed restore mode. It never forwards arbitrary BAT arguments.

## Adapter identity

Before every write or restore, the payload verifies the adapter interface GUID, PnP instance ID and driver version. Initial selection additionally requires Windows' current Internet path to resolve to a connected physical WiFi adapter and cross-checks the interface GUID reported by `netsh wlan`.

## Preferred-band selection

The script uses the driver's public advanced-property data and accepts a target only when one enum value uniquely and unambiguously expresses a 5 GHz preference. Values that imply “5 GHz only,” combine 5/6 GHz, or cannot be confidently localized are rejected. No raw OEM registry value is guessed.

## Transaction model

```mermaid
stateDiagram-v2
    [*] --> OptimizePending: Snapshot persisted
    OptimizePending --> OptimizePending: Attempted flag persisted before each write
    OptimizePending --> CommitReady: Restart and write-back verification pass
    CommitReady --> LastSuccess: Durable success record written, then pending removed
    OptimizePending --> [*]: Compare-and-swap rollback succeeds
    LastSuccess --> RestorePending: User requests restore
    RestorePending --> RestoreComplete: Original values restored and verified
    RestoreComplete --> [*]: Recovery record consumed
```

Rollback is compare-and-swap: an untouched old value is a no-op; the transaction's new value may be changed back to its old value; an unrelated third value is not overwritten.

Commit finalization writes and verifies `LastSuccess` before deleting `OptimizePending`. A crash in that narrow window may leave both records. Startup resolves the pending transaction first, so the duplicate durable record does not authorize an untracked write.

## Local state

State is stored under `%ProgramData%\WiFi5GOptimizerSafeV41` with an administrators/SYSTEM-only protected ACL. The implementation rejects reparse points, validates schema and identity fields, writes through a flushed temporary file, atomically replaces or moves the target, then reopens and byte-verifies it. A replacement backup is removed only after successful verification.

The snapshot does not store the SSID. `last-result.txt` may contain the SSID and adapter name for local troubleshooting and must be redacted before sharing.

## Build contract

`tools/Build-Release.ps1` performs this order:

1. Encode `src/elevated-runner.ps1` as UTF-16LE Base64.
2. Generate the optimizer with CRLF and UTF-8 without BOM.
3. Hash the exact optimizer bytes.
4. Generate the restore artifact with that fixed hash.
5. Emit `release-manifest.json` and `SHA256SUMS.txt`.

`tools/Test-ReproducibleBuild.ps1` rebuilds into a temporary directory and requires byte-for-byte equality with `dist`.
