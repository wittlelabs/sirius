# Sirius: Wittle Labs handoff

Sirius is an open-source macOS ambient assistant that sends voice or typed requests to locally installed agent CLIs. Upstream is [humanitas-labs/sirius](https://github.com/humanitas-labs/sirius); Wittle Labs now has a [fork](https://github.com/wittlelabs/sirius). This checkout starts at upstream commit `2f43bd4`. `origin` points to the fork and `upstream` to the original.

## Requested outcome

Install a working application from the fork, using the user's existing Codex account and CLI as the agent. Diagnose and fix the Codex launch environment, check and update the available Codex models, and leave a maintainable Wittle Labs product foundation. Verify the app actually launches Codex and completes a real interaction. Preserve the user's existing settings and data.

## Findings

- The existing `/Applications/Sirius.app` failed to start Codex. `~/Library/Logs/Sirius/sirius.log` reports `env: node: No such file or directory` when `codex app-server` starts. The log contains no request text according to upstream, but review before sharing it.
- On this Mac, `~/.local/bin/codex` is an npm JavaScript entry point with `#!/usr/bin/env node`; `node` is also in `~/.local/bin`. A GUI app inherits a different PATH from an interactive shell. Sirius detects the absolute Codex path but `Sources/SiriusAdapters/CodexAdapter.swift` builds the child PATH from the app's inherited environment plus its helpers, so finding Codex does not ensure that its Node interpreter is found. The version probe should be checked too. Address PATH resolution for both the probe and app-server, without hard-coding this user's home directory; test with a GUI-like environment and other common Node installations.
- `Sources/SiriusApp/Setup/AgentChoice.swift` has a hard-coded Codex model menu. It allows custom IDs and a default; verify available models against the installed CLI/account, preferably discover them dynamically with a sensible fallback. Avoid assuming every model is available to every account. Codex here is `codex-cli 0.177.4`.
- The upstream build/install instructions are `swift build && swift test` and `scripts/dev-install.sh`. The script replaces `/Applications/Sirius.app` after building and signing. There is no Developer ID signing identity on this machine, so a local build will be ad-hoc signed and permissions can reset after rebuilds. This machine currently uses Command Line Tools, not full Xcode; whether it can build all dependencies is unverified. A build was started and deliberately stopped during dependency resolution at the user's request.

## Next steps

1. Review project instructions, upstream architecture, Codex adapter/probe, existing tests and the local log. Check model discovery against the installed CLI's current app-server protocol and account.
2. Implement and test reliable executable/runtime environment handling and model choices. Include a regression test reproducing a GUI PATH where Codex and Node live in `~/.local/bin`.
3. Build and test, resolve any toolchain prerequisites, then install the built app. Confirm onboarding/settings use Codex and verify an end-to-end request and response. Report any permissions the user must grant.
4. Commit and push the changes to the Wittle Labs fork. Review upstream's Apache-2.0 license and notice when preparing future distribution.

No source code, user settings, or installed application was changed in this handoff. The existing app remains installed. The fork is public as inherited from upstream; the handoff contains local paths but no credentials.
