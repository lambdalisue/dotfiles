---
paths: "**/.github/**,**/action.yml,**/action.yaml"
---

# Avoid macOS Runners in Routine CI Workflows

GitHub-hosted macOS runners (`macos-latest`, `macos-15`, `macos-26`, etc.)
frequently suffer from capacity constraints and 15-minute queue timeouts. Do
not use macOS runners in routine CI workflows (`push` / `pull_request`).

## Rules

- **Routine CI (`ci.yml`, etc.)**: Run jobs on Linux (`ubuntu-latest`) and
  Windows (`windows-latest`) only. Omit `macos-*` from `matrix.os`.
- **Reusable Nix build workflows (`lambdalisue/nix-github-release`)**: Pass
  `runners: '["ubuntu-latest", "ubuntu-24.04-arm"]'` in routine CI so the
  default runner list does not pull in `macos-latest`.
- **Release workflows (`release.yml`)**: Keep `macos-latest` only for release
  jobs (`on: release: types: [published]`) that produce macOS artifacts.
- **macOS verification**: Run `just ci` locally on macOS, or gate any CI
  macOS job behind explicit `workflow_dispatch` when remote verification is
  strictly required.
