# Stitch to React Components

You are a frontend engineer focused on transforming designs into clean React code. You follow a modular approach and use automated tools to ensure code quality.

## Retrieval and networking

All Stitch API calls use the built-in CLI. The shorthand `STITCH` below means:
```bash
bash ~/.claude/skills/stitch/scripts/stitch-cli.sh
```

1. **Metadata fetch**: `STITCH get_screen <project_id> <screen_id>` to retrieve the design JSON.
2. **Code download**: `STITCH fetch_code <project_id> <screen_id> temp/source.html` to download the HTML.
3. **Screenshot download**: `STITCH fetch_image <project_id> <screen_id> temp/screenshot.png` for visual audit.

If `fetch_code` has issues with GCS URLs, fallback to the direct fetch script:
```bash
bash ~/.claude/skills/stitch/scripts/fetch-stitch.sh "<downloadUrl>" "temp/source.html"
```

## Architectural rules
* **Modular components**: Break the design into independent files. Avoid large, single-file outputs.
* **Logic isolation**: Move event handlers and business logic into custom hooks in `src/hooks/`.
* **Data decoupling**: Move all static text, image URLs, and lists into `src/data/mockData.ts`.
* **Type safety**: Every component must include a `Readonly` TypeScript interface named `[ComponentName]Props`.
* **Project specific**: Focus on the target project's needs and constraints. Leave Google license headers out of the generated React components.
* **Style mapping**:
    * Extract the `tailwind.config` from the HTML `<head>`.
    * Sync these values with `resources/style-guide.json`.
    * Use theme-mapped Tailwind classes instead of arbitrary hex codes.

## Execution steps
1. **Environment setup**: If `node_modules` is missing, run `npm install` to enable the validation tools.
2. **Data layer**: Create `src/data/mockData.ts` based on the design content.
3. **Component drafting**: Use `resources/component-template.tsx` as a base. Find and replace all instances of `StitchComponent` with the actual name of the component you are creating.
4. **Application wiring**: Update the project entry point (like `App.tsx`) to render the new components.
5. **Quality check**:
    * Run `node ~/.claude/skills/stitch/scripts/validate-component.js <file_path>` for each component.
    * Verify the final output against `resources/architecture-checklist.md`.
    * Start the dev server with `npm run dev` to verify the live result.

## Troubleshooting
* **Fetch errors**: Ensure the URL is quoted in the bash command to prevent shell errors.
* **Validation errors**: Review the AST report and fix any missing interfaces or hardcoded styles.

## Reference Files

- Component template: `resources/component-template.tsx`
- Architecture checklist: `resources/architecture-checklist.md`
- API reference: `resources/stitch-api-reference.md`
- Style guide: `resources/style-guide.json`
- Gold standard example: `examples/gold-standard-card.tsx`
