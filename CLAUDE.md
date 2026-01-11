# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

```bash
# Build and run
swift build && swift run

# Build .app bundle
./build-app.sh

# Install to Applications
cp -r ClaudeUsage.app /Applications/
```

## Architecture

macOS menu bar app displaying Claude API usage statistics. Runs as status bar item (no dock icon).

### Key Components

- **ClaudeUsageApp.swift** - Entry point, uses `@NSApplicationDelegateAdaptor` for menu bar
- **AppDelegate.swift** - NSStatusItem + NSPopover, auto-refresh every 30 min
- **ContentView.swift** - SwiftUI view with usage progress bars and settings
- **ClaudeAPI.swift** - Fetches from `api.anthropic.com/api/oauth/usage`
- **KeychainManager.swift** - Reads OAuth token from Claude Code's keychain entry (`Claude Code-credentials`)
- **LoginItemManager.swift** - Launch at login via `SMAppService`

### OAuth Token Source

App reads token from Claude Code CLI's keychain entry, parsing JSON to extract `claudeAiOauth.accessToken`. Manual token entry also supported.

### API Response

- `five_hour` / `seven_day` - utilization percentage + reset time
- `extra_usage` (optional) - monthly spending limit in cents

### Platform

- macOS 13+ (Ventura)
- Swift 5.7+
