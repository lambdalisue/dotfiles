---
paths: "**/.github/**,**/action.yml,**/action.yaml"
---

# Minimize macOS and Windows Runners

Use Linux for routine GitHub Actions checks. Minimize both macOS and
Windows runner usage; native runners are not the default OS matrix.

- Run routine PR and main tests, linting and platform-independent builds on
  Linux. Cross-compile other targets on Linux where practical, using tools
  such as cargo-zigbuild. Distinguish compilation/linking from execution.
- Reserve macOS and Windows runners for checks that actually require that
  OS: native runtime tests, OS-specific packaging, signing and installers.
  Keep those checks explicit and on demand, or in the release workflow.
- Do not add weekly or other scheduled native builds by default. Use a
  schedule only when the user explicitly requests it.
- Keep supported release targets. Reducing routine runner usage must not
  silently drop macOS or Windows artifacts or claim native runtime coverage
  from a cross-build.
- Check reusable workflows as well as visible job matrices. Pass Linux-only
  runner/target inputs explicitly so their defaults cannot start native
  jobs. For nix-github-release, use
  `runners: '["ubuntu-latest", "ubuntu-24.04-arm"]'` in routine CI.
- Pin cross toolchains, SDKs and deployment targets. Prove the real target
  builds before replacing native compilation, and keep the smallest native
  verification needed for runtime and distribution correctness.
