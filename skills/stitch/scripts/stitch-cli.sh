#!/bin/bash
# stitch-cli.sh — Direct CLI for Google Stitch API
# Replaces stitch-mcp by calling the Stitch JSON-RPC API via curl.
# Requires: gcloud CLI, jq, curl

set -euo pipefail

STITCH_URL="https://stitch.googleapis.com/mcp"
TIMEOUT=180
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# --- Auth & Config ---

get_project_id() {
  if [[ -n "${GOOGLE_CLOUD_PROJECT:-}" ]]; then
    echo "$GOOGLE_CLOUD_PROJECT"
  elif [[ -n "${GCLOUD_PROJECT:-}" ]]; then
    echo "$GCLOUD_PROJECT"
  else
    local proj
    proj=$(gcloud config get-value project 2>/dev/null || true)
    if [[ -n "$proj" && "$proj" != "(unset)" ]]; then
      echo "$proj"
    else
      echo "ERROR: No project ID. Set GOOGLE_CLOUD_PROJECT or run: gcloud config set project YOUR_PROJECT" >&2
      exit 1
    fi
  fi
}

get_token() {
  gcloud auth application-default print-access-token 2>/dev/null || {
    echo "ERROR: Auth failed. Run: gcloud auth application-default login" >&2
    exit 1
  }
}

# --- Core API Call ---

call_api() {
  local method="$1"
  local params="$2"
  local project_id
  project_id=$(get_project_id)
  local token
  token=$(get_token)

  local body
  body=$(jq -n \
    --arg method "$method" \
    --argjson params "$params" \
    '{jsonrpc: "2.0", method: $method, params: $params, id: (now | floor)}')

  local response
  response=$(curl -s -f --max-time "$TIMEOUT" \
    -X POST "$STITCH_URL" \
    -H "Authorization: Bearer $token" \
    -H "X-Goog-User-Project: $project_id" \
    -H "Content-Type: application/json" \
    -d "$body" 2>&1) || {
    echo "ERROR: API call failed for $method" >&2
    echo "$response" >&2
    exit 1
  }

  # Check for JSON-RPC error
  local err
  err=$(echo "$response" | jq -r '.error // empty' 2>/dev/null || true)
  if [[ -n "$err" && "$err" != "null" ]]; then
    echo "ERROR: $(echo "$response" | jq -r '.error.message // .error')" >&2
    exit 1
  fi

  echo "$response"
}

call_tool() {
  local tool_name="$1"
  local tool_args="$2"
  call_api "tools/call" "$(jq -n --arg name "$tool_name" --argjson args "$tool_args" '{name: $name, arguments: $args}')"
}

# --- Commands ---

cmd_list_projects() {
  local filter="${1:-view=owned}"
  local result
  result=$(call_tool "list_projects" "$(jq -n --arg f "$filter" '{filter: $f}')")
  echo "$result" | jq '.result'
}

cmd_create_project() {
  local title="${1:-}"
  local args='{}'
  if [[ -n "$title" ]]; then
    args=$(jq -n --arg t "$title" '{displayName: $t}')
  fi
  local result
  result=$(call_tool "create_project" "$args")
  echo "$result" | jq '.result'
}

cmd_get_project() {
  local project_id="$1"
  local result
  result=$(call_tool "get_project" "$(jq -n --arg n "projects/$project_id" '{name: $n}')")
  echo "$result" | jq '.result'
}

cmd_list_screens() {
  local project_id="$1"
  local result
  result=$(call_tool "list_screens" "$(jq -n --arg p "$project_id" '{projectId: $p}')")
  echo "$result" | jq '.result'
}

cmd_get_screen() {
  local project_id="$1"
  local screen_id="$2"
  local result
  result=$(call_tool "get_screen" "$(jq -n --arg p "$project_id" --arg s "$screen_id" '{projectId: $p, screenId: $s}')")
  echo "$result" | jq '.result'
}

cmd_generate() {
  local project_id="$1"
  local prompt="$2"
  local device_type="${3:-DESKTOP}"
  local result
  result=$(call_tool "generate_screen_from_text" "$(jq -n \
    --arg p "$project_id" \
    --arg pr "$prompt" \
    --arg d "$device_type" \
    '{projectId: $p, prompt: $pr, deviceType: $d}')")
  echo "$result" | jq '.result'
}

cmd_fetch_code() {
  local project_id="$1"
  local screen_id="$2"
  local output="${3:-}"

  # Get screen metadata
  local screen_json
  screen_json=$(cmd_get_screen "$project_id" "$screen_id")

  # Find HTML download URL (look in htmlCode.downloadUrl or first downloadUrl)
  local url
  url=$(echo "$screen_json" | jq -r '
    (.content // [])[] |
    select(.type == "text") | .text' 2>/dev/null | jq -r '
    .. | .htmlCode? // empty | .downloadUrl // empty' 2>/dev/null | head -1)

  # Fallback: search recursively for any downloadUrl
  if [[ -z "$url" || "$url" == "null" ]]; then
    url=$(echo "$screen_json" | jq -r '.. | .downloadUrl? // empty' 2>/dev/null | head -1)
  fi

  if [[ -z "$url" || "$url" == "null" ]]; then
    # Try to get code content directly from the response
    local content
    content=$(echo "$screen_json" | jq -r '.. | .htmlCode? // empty | .content? // empty' 2>/dev/null | head -1)
    if [[ -n "$content" && "$content" != "null" ]]; then
      if [[ -n "$output" ]]; then
        echo "$content" > "$output"
        echo "Saved HTML to $output" >&2
      fi
      echo "$content"
      return 0
    fi
    echo "ERROR: No code download URL found in screen data" >&2
    exit 1
  fi

  # Download the HTML
  local html
  html=$(curl -sL -f "$url") || {
    echo "ERROR: Failed to download HTML from $url" >&2
    exit 1
  }

  if [[ -n "$output" ]]; then
    echo "$html" > "$output"
    echo "Saved HTML to $output" >&2
  fi
  echo "$html"
}

cmd_fetch_image() {
  local project_id="$1"
  local screen_id="$2"
  local output="${3:-screen_${screen_id}.png}"

  # Get screen metadata
  local screen_json
  screen_json=$(cmd_get_screen "$project_id" "$screen_id")

  # Find image URL (screenshot.downloadUrl priority)
  local url
  url=$(echo "$screen_json" | jq -r '.. | .screenshot? // empty | .downloadUrl? // empty' 2>/dev/null | head -1)

  # Fallback: any downloadUrl that looks like an image
  if [[ -z "$url" || "$url" == "null" ]]; then
    url=$(echo "$screen_json" | jq -r '
      [.. | .downloadUrl? // empty | select(test("\\.(png|jpg|jpeg)") or test("googleusercontent\\.com"))] | first // empty
    ' 2>/dev/null)
  fi

  if [[ -z "$url" || "$url" == "null" ]]; then
    echo "ERROR: No image URL found in screen data" >&2
    exit 1
  fi

  curl -sL -f -o "$output" "$url" || {
    echo "ERROR: Failed to download image from $url" >&2
    exit 1
  }
  echo "Saved image to $output"
}

cmd_extract_design() {
  local project_id="$1"
  local screen_id="$2"

  # Get the HTML code
  local html
  html=$(cmd_fetch_code "$project_id" "$screen_id" 2>/dev/null) || {
    echo "ERROR: Could not fetch screen code for design extraction" >&2
    exit 1
  }

  echo "Based on the following design system:"
  echo ""

  # Extract Tailwind config
  local tw_config
  tw_config=$(echo "$html" | grep -oP 'tailwind\.config\s*=\s*\K\{[^<]*\}' 2>/dev/null | head -1 || true)
  if [[ -n "$tw_config" ]]; then
    echo "### Design Tokens (Tailwind)"
    echo "Use these EXACT colors and fonts:"
    echo '```json'
    echo "$tw_config"
    echo '```'
    echo ""
  fi

  # Extract component patterns
  local found=0
  for pattern in "TopAppBar" "BottomNavigation" "Floating Action Button"; do
    local match
    match=$(echo "$html" | grep -oP "<!--\s*${pattern}\s*-->\K[\s\S]*?(?=<!--)" 2>/dev/null | head -1 || true)
    if [[ -n "$match" ]]; then
      found=1
      echo "### ${pattern} Style"
      echo "Replicate this structure:"
      echo '```html'
      echo "$match"
      echo '```'
      echo ""
    fi
  done

  if [[ "$found" -eq 0 && -z "$tw_config" ]]; then
    echo "### UI Style"
    echo "(No explicit component comments found. Refer to screenshot for layout.)"
  fi
}

cmd_help() {
  cat <<'HELP'
stitch-cli.sh — Direct CLI for Google Stitch API

Usage: stitch-cli.sh <command> [args...]

Commands:
  list_projects [filter]                       List projects (default filter: "view=owned")
  create_project [title]                       Create a new project
  get_project <project_id>                     Get project details
  list_screens <project_id>                    List screens in a project
  get_screen <project_id> <screen_id>          Get screen metadata
  generate <project_id> <prompt> [device]      Generate screen from text (device: DESKTOP|MOBILE)
  fetch_code <project_id> <screen_id> [file]   Download screen HTML code
  fetch_image <project_id> <screen_id> [file]  Download screen screenshot
  extract_design <project_id> <screen_id>      Extract design context (colors, fonts, components)
  help                                         Show this help

Requirements: gcloud CLI, jq, curl
Auth: gcloud auth application-default login

Examples:
  stitch-cli.sh list_projects
  stitch-cli.sh list_screens 13534454087919359824
  stitch-cli.sh generate 13534454087919359824 "A modern login page with dark theme"
  stitch-cli.sh fetch_code 13534454087919359824 abc123 output.html
  stitch-cli.sh extract_design 13534454087919359824 abc123
HELP
}

# --- Main ---

command="${1:-help}"
shift || true

case "$command" in
  list_projects)    cmd_list_projects "$@" ;;
  create_project)   cmd_create_project "$@" ;;
  get_project)      cmd_get_project "$@" ;;
  list_screens)     cmd_list_screens "$@" ;;
  get_screen)       cmd_get_screen "$@" ;;
  generate|generate_screen_from_text) cmd_generate "$@" ;;
  fetch_code|fetch_screen_code)       cmd_fetch_code "$@" ;;
  fetch_image|fetch_screen_image)     cmd_fetch_image "$@" ;;
  extract_design|extract_design_context) cmd_extract_design "$@" ;;
  help|--help|-h)   cmd_help ;;
  *)
    echo "Unknown command: $command" >&2
    cmd_help >&2
    exit 1
    ;;
esac
