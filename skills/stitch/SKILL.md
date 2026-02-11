---
name: stitch
description: Complete Google Stitch operations - generate UI screens, analyze design systems, enhance prompts, convert to React, build multi-page sites autonomously, create walkthrough videos, integrate shadcn/ui. Use when user mentions Stitch, UI generation, design systems, or any related workflow.
allowed-tools:
  - "Bash"
  - "Read"
  - "Write"
  - "web_fetch"
---

# Google Stitch - Complete Operations Skill

End-to-end skill for working with Google Stitch, an AI-powered UI/UX design platform. This skill includes a built-in CLI (`stitch-cli.sh`) that calls the Stitch API directly — no MCP server needed. 7 specialized workflow modes cover the full lifecycle from idea to production.

## Prerequisites

### Google Cloud Auth (One-time)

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

If this returns your projects, you're ready.

### Requirements

- `gcloud` CLI installed and authenticated
- `jq` installed (`brew install jq` on macOS)
- `curl` installed (standard on macOS/Linux)

## Stitch CLI Reference

All Stitch API operations use the built-in CLI. The shorthand `STITCH` below means:
```bash
bash ~/.claude/skills/stitch/scripts/stitch-cli.sh
```

| Command | Purpose |
|---------|---------|
| `STITCH list_projects` | List all your Stitch projects |
| `STITCH create_project [title]` | Create a new Stitch workspace |
| `STITCH get_project <id>` | Get project details and design theme |
| `STITCH list_screens <project_id>` | List all screens in a project |
| `STITCH get_screen <project_id> <screen_id>` | Get screen metadata (JSON) |
| `STITCH generate <project_id> "<prompt>" [DESKTOP\|MOBILE]` | Generate a new screen from text |
| `STITCH fetch_code <project_id> <screen_id> [output.html]` | Download screen HTML code |
| `STITCH fetch_image <project_id> <screen_id> [output.png]` | Download screen screenshot |
| `STITCH extract_design <project_id> <screen_id>` | Extract design DNA (colors, fonts, components) |

For detailed parameters, see `resources/stitch-cli-reference.md`.

## Workflow Router

When a user mentions Stitch or related workflows, route to the appropriate mode based on intent:

| User Intent | Keywords/Context | Mode | File |
|-------------|-----------------|------|------|
| Analyze existing design | "design system", "DESIGN.md", "analyze colors/fonts", "extract design" | Design System Analysis | `modes/design-system.md` |
| Improve a prompt | "enhance prompt", "better prompt", "optimize prompt", "polish this" | Prompt Enhancement | `modes/prompt-enhancement.md` |
| Generate a screen | "generate", "create screen", "make a page", "build UI" | Screen Generation | (inline below) |
| Convert to React | "React component", "convert to code", "Vite", "component" | React Conversion | `modes/react-conversion.md` |
| Build full site | "build site", "autonomous", "loop", "multi-page", "baton" | Autonomous Site Building | `modes/build-loop.md` |
| Create video | "walkthrough", "video", "Remotion", "demo video" | Video Walkthrough | `modes/video-generation.md` |
| Use shadcn/ui | "shadcn", "ui components", "Radix", "component library" | shadcn/ui Integration | `modes/shadcn-integration.md` |

**If intent is unclear**, ask the user which workflow they need. Multiple modes can be combined in sequence (e.g., enhance prompt → generate → convert to React).

---

## Mode 1: Design System Analysis

**Goal:** Analyze a Stitch project's screens and produce a `DESIGN.md` file capturing the complete visual language in semantic, designer-friendly terms.

**When to use:** Before starting multi-page projects, or when you need consistent design across screens.

**Key steps:**
1. Retrieve screen metadata and HTML via CLI
2. Extract colors, typography, spacing, and component patterns
3. Translate technical values into descriptive language
4. Output a structured `DESIGN.md` file

**Full instructions:** Read `modes/design-system.md`
**Example output:** `examples/DESIGN.md`

---

## Mode 2: Prompt Enhancement

**Goal:** Transform vague UI ideas into polished, Stitch-optimized prompts with proper structure, design tokens, and UI/UX keywords.

**When to use:** Before generating a screen, or when a user's prompt needs improvement.

**Key steps:**
1. Assess what's missing (platform, structure, colors, components)
2. Check for existing `DESIGN.md` to inject design system context
3. Apply keyword enhancement, vibe amplification, and page structuring
4. Output a formatted prompt ready for Stitch

**Full instructions:** Read `modes/prompt-enhancement.md`
**Keyword reference:** `resources/keywords.md`

---

## Mode 3: Screen Generation (Core Operation)

**Goal:** Generate a new UI screen using the Stitch API.

This is the core operation that other modes build upon.

### Step-by-Step

1. **Find or create project:**
   ```bash
   bash ~/.claude/skills/stitch/scripts/stitch-cli.sh list_projects
   # → Find project, extract numeric ID from name field (e.g., "projects/13534454087919359824")
   ```
   Or create a new one:
   ```bash
   bash ~/.claude/skills/stitch/scripts/stitch-cli.sh create_project "My App"
   ```

2. **Prepare the prompt:**
   - If a `DESIGN.md` exists, include the design system block
   - Structure the prompt with page sections
   - Use specific UI/UX keywords (see `resources/keywords.md`)
   - Consider running through Mode 2 (Prompt Enhancement) first

3. **Generate the screen:**
   ```bash
   bash ~/.claude/skills/stitch/scripts/stitch-cli.sh generate 13534454087919359824 "A modern login page with dark theme" DESKTOP
   ```

4. **Retrieve the result:**
   ```bash
   # Download HTML code
   bash ~/.claude/skills/stitch/scripts/stitch-cli.sh fetch_code 13534454087919359824 SCREEN_ID output.html

   # Download screenshot
   bash ~/.claude/skills/stitch/scripts/stitch-cli.sh fetch_image 13534454087919359824 SCREEN_ID output.png
   ```

5. **Save locally:**
   - Save HTML to your project (e.g., `queue/{page}.html` or `public/{page}.html`)
   - Save screenshot for reference

### The "Designer Flow" (Consistency)

For multi-screen projects, use `extract_design` to maintain consistency:

1. **Extract:** `stitch-cli.sh extract_design <project_id> <screen_id>`
2. **Generate:** Use the extracted context in your prompt for the new screen
3. **Result:** New screen matches existing design language

---

## Mode 4: React Conversion

**Goal:** Convert Stitch-generated HTML designs into modular, type-safe React/Vite components with automated validation.

**When to use:** After generating screens, when you need production React code.

**Key steps:**
1. Fetch screen HTML and metadata via CLI
2. Extract Tailwind config and map to theme
3. Break into modular components with proper TypeScript interfaces
4. Validate with AST-based tooling

**Full instructions:** Read `modes/react-conversion.md`
**Component template:** `resources/component-template.tsx`
**Example:** `examples/gold-standard-card.tsx`

---

## Mode 5: Autonomous Site Building

**Goal:** Iteratively build complete websites using a "baton" system where each iteration generates a page and prepares instructions for the next.

**When to use:** Building multi-page sites autonomously, with or without human review between iterations.

**Key steps:**
1. Read the baton (`next-prompt.md`) for current page task
2. Consult `SITE.md` (sitemap/roadmap) and `DESIGN.md` (visual system)
3. Generate page with Stitch, integrate into site structure
4. Update documentation and prepare next baton

**Full instructions:** Read `modes/build-loop.md`
**Baton format:** `resources/baton-schema.md`
**Example site:** `examples/SITE.md`

---

## Mode 6: Video Walkthrough

**Goal:** Generate professional walkthrough videos from Stitch project screens using Remotion with transitions, zoom effects, and text overlays.

**When to use:** Creating demo videos, presentations, or walkthroughs of designed screens.

**Key steps:**
1. Retrieve all screens from a Stitch project
2. Download screenshots and create a manifest
3. Generate Remotion components (ScreenSlide + WalkthroughComposition)
4. Preview, refine, and render the video

**Full instructions:** Read `modes/video-generation.md`
**Slide template:** `resources/screen-slide-template.tsx`
**Example:** `examples/WalkthroughComposition.tsx`

---

## Mode 7: shadcn/ui Integration

**Goal:** Discover, install, and customize shadcn/ui components for building polished applications with accessible, customizable UI.

**When to use:** When building React applications that need a component system, or when combining Stitch designs with shadcn/ui components.

**Key steps:**
1. Set up shadcn/ui in the project (init or create)
2. Discover and install components from the catalog
3. Customize themes, variants, and styles
4. Compose complex layouts from building blocks

**Full instructions:** Read `modes/shadcn-integration.md`
**Component catalog:** `resources/shadcn-catalog.md`
**Setup guide:** `resources/shadcn-setup.md`

---

## Quick Start Workflows

### Idea → Screen (2 steps)
1. **Enhance** the idea using Mode 2 (prompt enhancement)
2. **Generate** the screen using Mode 3 (screen generation)

### Screen → React (2 steps)
1. **Fetch** the screen code/image via CLI
2. **Convert** to React components using Mode 4

### Full Site (loop)
1. **Analyze** an existing screen → `DESIGN.md` (Mode 1)
2. **Create** `SITE.md` with vision and roadmap
3. **Write** first baton (`next-prompt.md`)
4. **Run** the build loop (Mode 5) — repeat until site is complete

### Design → Video
1. **List** all screens in the Stitch project
2. **Download** screenshots for each screen
3. **Generate** Remotion composition (Mode 6)
4. **Render** the walkthrough video

### Stitch + shadcn/ui
1. **Generate** screens with Stitch (Mode 3)
2. **Convert** to React (Mode 4)
3. **Enhance** with shadcn/ui components (Mode 7) for forms, dialogs, tables, etc.

---

## Troubleshooting

### Auth & Connection Issues

| Problem | Solution |
|---------|----------|
| `stitch-cli.sh` returns auth error | Run: `gcloud auth application-default login` |
| `gcloud CLI not found` | Install Google Cloud SDK: https://cloud.google.com/sdk/docs/install |
| `jq: command not found` | Install: `brew install jq` (macOS) or `apt install jq` (Linux) |
| Wrong project | Run: `gcloud config set project YOUR_PROJECT_ID` |

### Generation Issues

| Problem | Solution |
|---------|----------|
| Generated screen looks wrong | Enhance prompt with design system block, be more specific |
| Inconsistent styles across screens | Use `extract_design` before generating new screens |
| Generation timeout | Simplify the prompt, retry (3 min timeout) |
| No screens in project | Generate first screen, or check project ID is correct |

### Download Issues

| Problem | Solution |
|---------|----------|
| `fetch_code` returns empty | Check screen has been fully generated, try `get_screen` first |
| Image download fails | Use the download script: `bash scripts/download-asset.sh <url> <path>` |
| HTML fetch fails on GCS URLs | Use `bash scripts/fetch-stitch.sh <url> <path>` for reliable download |

### Validation Issues

| Problem | Solution |
|---------|----------|
| Component validation fails | Check for missing Props interface or hardcoded hex values |
| TypeScript errors | Verify imports and interface definitions |
| Style inconsistencies | Compare against `resources/architecture-checklist.md` |

## File Map

```
~/.claude/skills/stitch/
├── SKILL.md                          # This file — main entry point
├── modes/
│   ├── design-system.md             # Mode 1: Design system analysis
│   ├── prompt-enhancement.md        # Mode 2: Prompt enhancement
│   ├── react-conversion.md         # Mode 4: React component conversion
│   ├── build-loop.md               # Mode 5: Autonomous site building
│   ├── video-generation.md         # Mode 6: Video walkthrough
│   └── shadcn-integration.md       # Mode 7: shadcn/ui integration
├── scripts/
│   ├── stitch-cli.sh               # Built-in Stitch API CLI (replaces MCP server)
│   ├── fetch-stitch.sh             # Reliable HTML download from GCS
│   ├── download-asset.sh           # Asset download helper
│   └── validate-component.js       # AST-based React component validator
├── resources/
│   ├── stitch-cli-reference.md     # Complete CLI reference
│   ├── keywords.md                 # UI/UX keyword vocabulary
│   ├── baton-schema.md             # Baton file format spec
│   ├── stitch-api-reference.md     # Stitch API metadata reference
│   ├── component-template.tsx      # React component starter template
│   ├── architecture-checklist.md   # React quality gate checklist
│   ├── style-guide.json            # Theme and style tokens
│   ├── composition-checklist.md    # Remotion video checklist
│   ├── screen-slide-template.tsx   # Remotion slide component template
│   ├── shadcn-setup.md             # shadcn/ui project setup guide
│   ├── shadcn-catalog.md           # shadcn/ui component catalog
│   ├── shadcn-customization.md     # shadcn/ui theming and customization
│   └── site-template.md            # SITE.md and DESIGN.md templates
└── examples/
    ├── DESIGN.md                    # Example design system output
    ├── SITE.md                      # Example site documentation
    ├── next-prompt.md               # Example baton file
    ├── gold-standard-card.tsx       # Reference React component
    ├── WalkthroughComposition.tsx   # Example Remotion composition
    ├── screens.json                 # Example video manifest
    ├── auth-layout.tsx              # shadcn/ui auth layout example
    ├── data-table.tsx               # shadcn/ui data table example
    └── form-pattern.tsx             # shadcn/ui form pattern example
```
