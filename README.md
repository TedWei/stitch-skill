# Stitch Skill

Complete Google Stitch operations as a single agent skill — no MCP server required.

Generate UI screens, analyze design systems, enhance prompts, convert to React, build multi-page sites autonomously, create walkthrough videos, and integrate shadcn/ui.

## Install

```bash
npx skills add TedWei/stitch-skill --skill stitch --global
```

Or with `add-skill`:

```bash
npx add-skill TedWei/stitch-skill --skill stitch --global
```

## Prerequisites

- **Google Cloud SDK** (`gcloud`) installed and authenticated
- **jq** installed (`brew install jq` on macOS)

### One-time Google Cloud setup

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
gcloud auth application-default set-quota-project YOUR_PROJECT_ID
gcloud beta services mcp enable stitch.googleapis.com
```

### Verify

```bash
bash ~/.claude/skills/stitch/scripts/stitch-cli.sh list_projects
```

## What's Included

This skill merges [stitch-skills](https://github.com/google-labs-code/stitch-skills) (6 agent skills) and [stitch-mcp](https://github.com/Kargatharaakash/stitch-mcp) (MCP server) into a single self-contained skill with a built-in CLI.

### 7 Workflow Modes

| Mode | Purpose |
|------|---------|
| **Design System Analysis** | Analyze Stitch screens → produce `DESIGN.md` |
| **Prompt Enhancement** | Transform vague ideas → Stitch-optimized prompts |
| **Screen Generation** | Generate new UI screens via Stitch API |
| **React Conversion** | Convert Stitch HTML → modular React/Vite components |
| **Autonomous Site Building** | Iteratively build multi-page sites with baton system |
| **Video Walkthrough** | Create Remotion walkthrough videos from screens |
| **shadcn/ui Integration** | Discover, install, customize shadcn/ui components |

### Built-in CLI (`stitch-cli.sh`)

Replaces the MCP server entirely. Calls the Stitch JSON-RPC API directly via `curl`.

```bash
stitch-cli.sh list_projects              # List all projects
stitch-cli.sh create_project "My App"    # Create new project
stitch-cli.sh list_screens <id>          # List screens
stitch-cli.sh generate <id> "prompt"     # Generate screen
stitch-cli.sh fetch_code <id> <sid>      # Download HTML
stitch-cli.sh fetch_image <id> <sid>     # Download screenshot
stitch-cli.sh extract_design <id> <sid>  # Extract design DNA
```

### File Structure

```
skills/stitch/
├── SKILL.md                    # Main entry point with workflow router
├── modes/                      # 6 detailed mode files
├── scripts/
│   ├── stitch-cli.sh          # Built-in Stitch API CLI
│   ├── fetch-stitch.sh        # GCS download helper
│   ├── download-asset.sh      # Asset download helper
│   └── validate-component.js  # React component validator
├── resources/                  # 13 reference files
└── examples/                   # 9 example files
```

## Quick Start

### Generate a screen

```
Use Stitch to generate a modern dashboard with dark theme for my project
```

### Full site build

```
Build a multi-page furniture site using Stitch with autonomous loop
```

### Design system analysis

```
Analyze my Stitch project and create a DESIGN.md
```

## Credits

Built on top of:
- [stitch-skills](https://github.com/google-labs-code/stitch-skills) by Google Labs (Apache 2.0)
- [stitch-mcp](https://github.com/Kargatharaakash/stitch-mcp) by Aakash Kargathara (Apache 2.0)

## License

Apache 2.0
