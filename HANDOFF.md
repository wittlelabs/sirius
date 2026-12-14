# Sirius at Wittle Labs

Sirius is an open-source macOS ambient assistant that sends voice or typed requests to locally installed agent CLIs. Upstream is [humanitas-labs/sirius](https://github.com/humanitas-labs/sirius); Wittle Labs now has a [fork](https://github.com/wittlelabs/sirius). This checkout starts at upstream commit `2f43bd4`. `origin` points to the fork and `upstream` to the original.

## Codex integration

The original app reported `env: node: No such file or directory`. It found the absolute path to the npm Codex launcher, which uses `#!/usr/bin/env node`, but the GUI process had a PATH without Node. The adapter now uses the same environment for its version check and app server, including the executable's directory and common installer locations.

Settings → Agents → Codex loads the available models through Codex's [app-server model catalog](https://developers.openai.com/codex/app-server#list-models-modellist). The picker retains the Codex default and any saved custom model. With Codex CLI 0.177.4, a live check with a minimal GUI PATH returned nine models and completed a real turn.

## Build and install

Run `swift test` with Xcode and `scripts/dev-install.sh` to build, sign, and install. The speech dependency needs a recent macOS SDK. The local build used Swift 6.3.3 and Apple's macOS 26.5 SDK via `SDKROOT`, without replacing the system Command Line Tools. The GitHub Actions workflow builds an Apple Silicon app archive and runs the full suite on a runner with Xcode.

Local builds turn off the upstream update feed so the Wittle Labs build stays installed. Developer ID signing keeps the app identity across updates. An ad-hoc build can ask for macOS permissions again after a rebuild.
