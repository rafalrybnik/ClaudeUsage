# Claude Usage

A macOS menu bar app that displays your Claude API usage limits.

> **Disclaimer:** This is an unofficial community project, not affiliated with or endorsed by Anthropic. The name "Claude" is used solely for informational purposes to describe the app's functionality.

![macOS](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.7-orange)

## Features

- Shows 5-hour and 7-day usage limits with progress bars
- Displays monthly spending (if enabled in your Claude account)
- Auto-refreshes every 30 minutes
- Launch at login option
- Reads OAuth token from Claude Code CLI (or manual entry)

## Installation

### From source

```bash
git clone https://github.com/your-username/claude-usage.git
cd claude-usage
./build-app.sh
cp -r ClaudeUsage.app /Applications/
```

### Requirements

- macOS 13 (Ventura) or later
- [Claude Code CLI](https://claude.ai/code) installed and authenticated (for automatic token loading)

## Usage

1. Click the **C** icon in your menu bar
2. If you have Claude Code CLI installed, click **Load from Keychain**
3. Otherwise, paste your OAuth token manually

### Getting an OAuth token manually

If you don't use Claude Code CLI, you can get your token from [claude.ai](https://claude.ai):

1. Open Developer Tools (Cmd+Option+I)
2. Go to Application → Cookies
3. Copy the value of the session cookie

## Development

```bash
# Build and run
swift build && swift run

# Build release .app
./build-app.sh
```

## License

MIT
