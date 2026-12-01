---
name: list-nix-updates
description: Audit application and developer-tool updates available for this repository's G14 NixOS configuration. Use for requests to check, list, compare, or tabulate G14 package updates; do not apply updates unless separately requested.
---

# List G14 Nix Updates

Produce a current-versus-available update report for `nixosConfigurations.g14` without modifying the repository.

## Audit workflow

1. Check the working tree and preserve all existing changes.
2. Inspect `flake.nix`, `flake.lock`, `hosts/g14`, imported modules, and local packages to identify:
   - packages explicitly installed or enabled for G14;
   - independently pinned flake inputs;
   - manually pinned versions or source revisions;
   - package combinations whose component versions are hidden, such as the .NET SDK bundle.
3. Copy the repository to a new temporary directory under `/tmp`. Run `nix flake update` only in that copy.
4. Evaluate the current and refreshed `nixosConfigurations.g14` package sets with Nix. Compare `pname` and `version`, and evaluate hidden component versions such as `dotnetCorePackages.sdk_8_0`, `sdk_9_0`, and `sdk_10_0` separately.
5. Check manual pins against authoritative upstream APIs. At minimum, cover `packages/rider.nix`, `packages/hypremoji.nix`, and source overrides in `modules/common.nix`. Prefer stable releases over unreleased branch heads unless the repository intentionally pins a branch head.
6. Report explicitly configured applications and developer tools. Exclude ordinary transitive libraries and low-level system closure changes from the main table; mention important driver or system updates separately when useful.

## Output

Lead with a Markdown table containing only available updates:

| Package | Current | Available | Source |
| --- | ---: | ---: | --- |

Then briefly identify notable packages or pins that are already current. If nothing is outdated, say so directly.

State the audit date, the source used for each manual comparison, and that the repository was not modified. Use direct links to official release pages or APIs for manual upstream checks.

This skill authorizes a read-only audit only. Do not update `flake.lock`, package definitions, checksums, documentation, or the active system unless the user separately asks to apply selected updates.
