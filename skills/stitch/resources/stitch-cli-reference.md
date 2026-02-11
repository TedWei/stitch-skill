# Stitch CLI Reference

Complete reference for the built-in `stitch-cli.sh` script that calls the Google Stitch API directly via `curl`. No MCP server needed.

## Usage

```bash
bash ~/.claude/skills/stitch/scripts/stitch-cli.sh <command> [args...]
```

## Authentication

Uses Google Cloud credentials. One-time setup:

```bash
gcloud auth login
gcloud config set project YOUR_PROJECT_ID
gcloud auth application-default set-quota-project YOUR_PROJECT_ID
gcloud beta services mcp enable stitch.googleapis.com
gcloud auth application-default login
```

Project ID is resolved in this order:
1. `GOOGLE_CLOUD_PROJECT` environment variable
2. `GCLOUD_PROJECT` environment variable
3. `gcloud config get-value project`

Access tokens are generated per-request via `gcloud auth application-default print-access-token`.

## Commands

### Project Management

#### `list_projects [filter]`
Lists all available Stitch projects for the authenticated user.

```bash
stitch-cli.sh list_projects              # Default: filter="view=owned"
stitch-cli.sh list_projects "view=owned"
```

**Returns:** JSON array of project objects with `name` field (e.g., `projects/13534454087919359824`).

---

#### `create_project [title]`
Creates a new Stitch workspace/project folder.

```bash
stitch-cli.sh create_project "My New App"
```

---

#### `get_project <project_id>`
Retrieves detailed information about a specific project.

```bash
stitch-cli.sh get_project 13534454087919359824
```

**Returns:** Project object including `designTheme` (color mode, fonts, roundness, custom colors).

---

### Screen Management

#### `list_screens <project_id>`
Lists all screens within a specific project.

```bash
stitch-cli.sh list_screens 13534454087919359824
```

**Returns:** JSON array of screen objects with titles, IDs, and metadata.

---

#### `get_screen <project_id> <screen_id>`
Gets complete metadata for a specific screen.

```bash
stitch-cli.sh get_screen 13534454087919359824 abc123
```

**Returns:** Complete screen object including `screenshot.downloadUrl`, `htmlCode.downloadUrl`, dimensions, and device type.

---

#### `generate <project_id> "<prompt>" [device_type]`
Generates a new screen from a text prompt.

```bash
stitch-cli.sh generate 13534454087919359824 "A modern login page with dark theme" DESKTOP
stitch-cli.sh generate 13534454087919359824 "Mobile shopping cart" MOBILE
```

**Parameters:**
- `project_id`: Numeric project ID
- `prompt`: Generation prompt (include design system block for consistency)
- `device_type`: `DESKTOP` (default) or `MOBILE`

**Timeout:** Generation can take up to 3 minutes.

---

### Design Extraction

#### `extract_design <project_id> <screen_id>`
Scans a screen's HTML to extract "Design DNA" — fonts, colors, layouts, and component patterns.

```bash
stitch-cli.sh extract_design 13534454087919359824 abc123
```

**Returns:** Formatted text containing:
- **Design Tokens (Tailwind)** — Colors and fonts from the Tailwind config
- **Component Styles** — HTML structures for Header/TopBar, Navigation, FAB, etc.

**The "Designer Flow":**
1. Extract design context from an existing screen
2. Use that context when generating new screens
3. Result: consistent design language across all screens

---

### Code & Asset Retrieval

#### `fetch_code <project_id> <screen_id> [output_file]`
Downloads the raw HTML/frontend code of a screen.

```bash
stitch-cli.sh fetch_code 13534454087919359824 abc123              # Print to stdout
stitch-cli.sh fetch_code 13534454087919359824 abc123 output.html  # Save to file
```

---

#### `fetch_image <project_id> <screen_id> [output_file]`
Downloads the high-res screenshot of a screen.

```bash
stitch-cli.sh fetch_image 13534454087919359824 abc123              # Saves to screen_abc123.png
stitch-cli.sh fetch_image 13534454087919359824 abc123 preview.png  # Custom filename
```

Image URL resolution priority:
1. `screenshot.downloadUrl` (explicit)
2. `downloadUrl` fields matching PNG/JPG patterns
3. `uri` fields matching image patterns

## Quick Reference

| Command | Args | Purpose |
|---------|------|---------|
| `list_projects` | `[filter]` | List all projects |
| `create_project` | `[title]` | Create new workspace |
| `get_project` | `<id>` | Get project details |
| `list_screens` | `<project_id>` | List screens in project |
| `get_screen` | `<project_id> <screen_id>` | Get screen metadata |
| `generate` | `<project_id> <prompt> [device]` | Generate new screen |
| `extract_design` | `<project_id> <screen_id>` | Extract design DNA |
| `fetch_code` | `<project_id> <screen_id> [file]` | Download HTML code |
| `fetch_image` | `<project_id> <screen_id> [file]` | Download screenshot |

## Error Handling

| Error | Meaning | Solution |
|-------|---------|----------|
| `Auth failed` | Credentials expired | Run: `gcloud auth application-default login` |
| `No project ID` | No project configured | Set `GOOGLE_CLOUD_PROJECT` or run: `gcloud config set project` |
| `API call failed` | Network or auth issue | Check internet, re-authenticate, verify project ID |
| `jq: command not found` | jq not installed | `brew install jq` (macOS) or `apt install jq` (Linux) |
| Timeout after 3 min | Generation too slow | Simplify prompt, retry |

## Technical Details

- **API Endpoint:** `https://stitch.googleapis.com/mcp`
- **Protocol:** JSON-RPC 2.0 over HTTPS
- **Timeout:** 180 seconds per request
- **Requirements:** `gcloud`, `jq`, `curl`
- **Platform:** macOS, Linux (Windows via WSL)
