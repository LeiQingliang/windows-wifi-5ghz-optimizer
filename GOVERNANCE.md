# Governance

This is a small, maintainer-led project. The maintainer is responsible for releases, security decisions and the final interpretation of the project's safety invariants.

## Decision principles

1. Preventing an uncertain device write takes priority over feature coverage or benchmark gains.
2. Every device change must be identifiable, reversible and verified.
3. Generated BAT artifacts and the versioned ZIP must be byte-reproducible from reviewed source; every container entry is content-verified and checksummed before publication.
4. Claims must match available evidence; no release may promise universal compatibility, zero risk or guaranteed speed.
5. Substantive changes are discussed in an issue or pull request with their failure and recovery paths documented.

Maintainer status may be extended to regular contributors after sustained, security-conscious participation. Governance changes are recorded through pull requests.
