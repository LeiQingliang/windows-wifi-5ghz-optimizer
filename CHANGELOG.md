# Changelog

All notable changes are documented here. The project follows [Semantic Versioning](https://semver.org/), and this file follows the structure of [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

No unreleased changes.

## [4.1.1] - 2026-08-02

### Fixed

- Capture successful native command stderr under Windows PowerShell 5.1 without treating progress output as a terminating publisher failure.
- Add an offline regression fixture covering native success, allowed failure, hard failure and caller error-preference restoration.

## [4.1.0] - 2026-08-02

This source tag was not published as a GitHub Release. Version 4.1.1 supersedes it after a publisher-only Windows PowerShell stderr handling defect was found before any Release draft was created.

### Added

- One-click administrator elevation and exact selection of the currently connected physical WiFi adapter.
- Strict multilingual mapping of driver-provided preferred-band values to a uniquely identified 5 GHz preference.
- Conservative power-management handling that skips Modern Standby and ambiguous WMI instances.
- Before/after link information and optional, metered-network-aware short download samples.
- Transactional snapshots, write-ahead `Attempted` markers, post-restart verification and paired emergency restore.
- Deterministic source-to-BAT build and fixed SHA-256 pairing between optimizer and restore artifacts.
- Deterministic versioned ZIP generation with fixed metadata and post-build entry-by-entry byte verification.
- Offline PowerShell 5.1 adversarial, environment-hardening, runner-integrity and rollback tests.
- UTF-8 BOM and CRLF enforcement for deterministic Windows PowerShell 5.1 decoding across system locales.

### Security

- Pre-CLR and elevated-stage environment scrubbing for profiler, startup-hook, module-path and AppDomain injection variables.
- Native absolute executable paths, disabled AutoRun/delayed expansion, explicitly enabled command extensions and trusted system environment reconstruction.
- Hash-and-execute-same-bytes protection across the UAC boundary.
- Protected, schema-checked ProgramData state with reparse-point rejection and compare-and-swap rollback.
- Read-only repository workflows and a draft-first local publisher that re-downloads and byte-verifies every payload, requires immutable Releases, and validates GitHub's release attestation.

### Known limitations

- Preferred 5 GHz is a driver preference, not a forced band lock or a throughput guarantee.
- Unknown OEM enum mappings, policy-restricted systems and unsupported adapters are skipped.
- The power-management setting is deliberately skipped on Modern Standby systems.
- Hosted CI validates parsing, mocks and byte contracts; it is not physical Windows 10/11 WiFi hardware coverage.

[Unreleased]: https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/compare/v4.1.1...HEAD
[4.1.1]: https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/tag/v4.1.1
[4.1.0]: https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/tag/v4.1.0
