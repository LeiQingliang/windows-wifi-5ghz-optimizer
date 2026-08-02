# Release Process

1. Update human-readable files under `src` and review the security invariants.
2. Set the semantic version in `VERSION`, the build command and the payload when applicable.
3. Run `tools/Build-Release.ps1`. The optimizer must be generated and hashed before the restore artifact.
4. Run `tests/Test-Release.ps1` with x64 and x86 Windows PowerShell 5.1.
5. Review `dist/release-manifest.json`, both exact BAT hashes, CRLF/no-BOM properties and the restore binding.
6. Update `CHANGELOG.md`, compatibility notes and security documentation.
7. Merge through a reviewed pull request with the required CI checks.
8. Create an annotated `vMAJOR.MINOR.PATCH` tag on the reviewed `origin/main` commit and push it once. Never replace assets under an existing published tag; publish a new patch version instead.
9. Enable GitHub immutable releases for the repository. From a clean, synchronized `main` checkout on an AMD64 Windows build host, run `tools/Publish-Release.ps1 -Tag vMAJOR.MINOR.PATCH`. It refuses a non-immutable repository or a different build-host architecture, rechecks repository/tag/version identity, reruns the offline gate under x64 and x86 Windows PowerShell 5.1, creates the package under x64 Windows PowerShell 5.1, creates a draft, uploads and downloads every asset for byte verification, and only then makes the Release public and verifies GitHub's release attestation.

Version policy:

- **Patch:** defect fixes, documentation, tests or compatibility hardening without expanded scope.
- **Minor:** new safely identifiable driver support or reversible functionality.
- **Major:** incompatible snapshot schema, recovery semantics, operating scope or platform-baseline changes.

Every repository workflow has `contents: read`, and external actions are pinned to full commit SHAs. Publication is an explicit maintainer action through an authenticated local GitHub CLI session; no tag-controlled repository workflow receives a write token. Any failure before the final publish command leaves a non-public draft. After GitHub accepts that command, a network or attestation read-back failure can make the publisher report an error even though the already byte-verified Release is public and immutable; inspect the Release before retrying.

The two generated BAT files are byte-reproducible. Release packaging is restricted to Windows PowerShell 5.1, uses an explicit eight-file allowlist with fixed order and timestamp, and the publisher invokes it through x64 Windows PowerShell 5.1 on an AMD64 host. The offline gate builds the ZIP twice, requires the same hash, reopens it and byte-verifies every entry. `RELEASE-ASSETS-SHA256.txt` and the immutable-release attestation additionally identify the exact published ZIP.
