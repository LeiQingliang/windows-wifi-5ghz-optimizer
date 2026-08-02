# Contributing

Thank you for helping improve this project. Safety and reversibility take priority over adding more tweaks or producing a larger benchmark number.

## Before opening a pull request

1. Discuss behavior changes in an issue first.
2. Work from a branch and keep the change narrowly scoped.
3. Use Windows PowerShell 5.1 as the compatibility baseline; passing only under `pwsh` is insufficient.
4. Run the offline release gate:

   ```powershell
   C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Release.ps1
   ```

5. If source changes, rebuild `dist` with `tools/Build-Release.ps1`. Never hand-edit a generated release BAT.
6. Preserve UTF-8 with BOM and CRLF for every `*.ps1`; Windows PowerShell 5.1 on non-UTF-8 system locales depends on this repository contract.
7. Update documentation and `CHANGELOG.md` when user-visible behavior changes.

## Safety invariants

A contribution must not weaken these rules:

- Identify the active physical WiFi path and bind writes to adapter GUID, PnP ID, driver version and expected SSID.
- Accept only a unique driver-provided enum value that clearly means a 5 GHz preference. Never guess registry values.
- Persist `OptimizePending` and the relevant `Attempted` flag before a device write.
- Roll back only an unchanged old value or this transaction's new value to its old value. Never overwrite a third-party value.
- Keep the optimizer and emergency restore artifacts paired; the restore artifact must pin the optimizer's exact SHA-256.
- Preserve hash-and-execute-same-bytes behavior across UAC and the two-stage hostile-environment cleanup.
- During optimization and interrupted-operation recovery, leave an adapter that started enabled in an enabled state after every restart attempt. During an explicit user restore, preserve whether the adapter was enabled or disabled when that restore was requested.
- Treat Modern Standby, ambiguous WMI instances and unknown OEM properties conservatively by skipping the write.
- Keep each speed sample bounded at 32 MiB, require an unrestricted Windows connection profile and revalidate adapter/SSID routing.
- Do not add global TCP, DNS, registry or service “optimizer” tweaks; driver deletion; task scheduling; telemetry; background persistence; permanent execution-policy changes; or attempts to defeat WDAC, AppLocker, constrained-language mode or enterprise policy.

## Testing boundaries

Hosted CI must remain offline after checkout and must never:

- Execute either `dist/*.bat` file.
- Elevate privileges or invoke `runas`.
- Modify, disable, enable or restart a network adapter.
- Execute the payload's live main flow or download a speed-test sample.

Hardware checks in `tests/manual` are read-only and are not part of pull-request CI. Describe any physical-device testing separately and never present it as universal coverage.

## Pull request description

Explain the motivation, risk level, affected safety invariants, crash/rollback windows, tests run, hardware coverage, recovery behavior and documentation changes. Generated BAT files and hashes must be reviewed as a pair.

Contributions are accepted under the repository's [MIT License](LICENSE). A contributor license agreement is not required.
