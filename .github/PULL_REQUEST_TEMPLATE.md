## Summary and motivation

<!-- What changed, why it is needed, and who is affected? -->

## Risk and recovery analysis

- Risk level: <!-- low / medium / high -->
- Device or privilege boundary affected:
- Crash/interruption windows:
- Verification method:
- Recovery or rollback behavior:

## Safety invariants

<!-- List every invariant from CONTRIBUTING.md that this change touches and explain why it remains true. -->

## Validation

- [ ] Windows PowerShell 5.1 offline release gate passes.
- [ ] x64 and x86 paths were considered.
- [ ] AST, byte/hash pairing and hostile-environment tests pass.
- [ ] Transaction/rollback mocks cover new failure windows.
- [ ] No hosted-CI path executes a release BAT, elevates, writes an adapter or downloads data.
- [ ] Physical-device testing, if performed, is described without overstating coverage.
- [ ] Recovery behavior was tested or the reason it was unaffected is documented.
- [ ] README/compatibility/security documentation and CHANGELOG were updated where needed.

## Generated artifacts

- [ ] `dist` was generated with `tools/Build-Release.ps1`, not hand-edited.
- [ ] Optimizer and emergency restore were reviewed and updated as a pair.
- [ ] New SHA-256 values and version changes are documented.

## Privacy

- [ ] Logs, screenshots and fixtures contain no SSIDs, usernames, IP/MAC addresses or full device instance IDs.
