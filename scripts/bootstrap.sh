#
//  bootstrap.sh
//  
//
//  Created by Fabian Ochoa on 12/8/26.
//

#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/bootstrap.sh <git-repo-url> <snake_case_app_name> ["Display App Name"] [org.domain]
#
# Example:
#   ./scripts/bootstrap.sh git@github.com:fabianochoa/party_trivia.git party_trivia "Party Trivia" com.fabianochoa

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <git-repo-url> <snake_case_app_name> [\"Display App Name\"] [org.domain]" >&2
  exit 1
fi

REPO_URL="$1"
APP_NAME="$2"
DISPLAY_NAME="${3:-$APP_NAME}"
ORG_DOMAIN="${4:-com.fabianochoa}"

if [[ ! "$APP_NAME" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "ERROR: <snake_case_app_name> must be valid Dart snake_case (e.g., party_trivia)." >&2
  exit 1
fi

TARGET_DIR="$(pwd)/$APP_NAME"
if [[ -e "$TARGET_DIR" ]]; then
  echo "ERROR: Target directory '$TARGET_DIR' already exists." >&2
  exit 1
fi

echo "==> Creating bare repository layout in $TARGET_DIR..."
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

git clone --bare "$REPO_URL" .bare
echo "gitdir: ./.bare" > .git

# Ensure bare repo fetches all remote branches cleanly
git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
git fetch origin

# Create main worktree first
git worktree add main main

# Enable repository git hooks (.githooks/pre-commit)
git -C main config core.hooksPath .githooks
chmod +x main/.githooks/pre-commit 2>/dev/null || true

# Rename template identifiers inside main worktree
echo "==> Renaming template identifiers to '$APP_NAME' ('$DISPLAY_NAME', '$ORG_DOMAIN.$APP_NAME')..."
cd "$TARGET_DIR/main"

python3 - "$APP_NAME" "$DISPLAY_NAME" "$ORG_DOMAIN" <<'PY'
import os
import sys

app_name = sys.argv[1]
display_name = sys.argv[2]
org_domain = sys.argv[3]
new_bundle_id = f"{org_domain}.{app_name}"

target_exts = {
    ".dart", ".yaml", ".yml", ".json", ".html", ".md",
    ".gradle", ".kts", ".xml", ".plist", ".pbxproj", ".xcconfig", ".swift", ".kt"
}

skip_dirs = {".git", ".bare", ".dart_tool", "build", ".idea", ".gradle"}

for root, dirs, files in os.walk("."):
    dirs[:] = [d for d in dirs if d not in skip_dirs]
    for filename in files:
        filepath = os.path.join(root, filename)
        _, ext = os.path.splitext(filename)
        if ext not in target_exts:
            continue
        try:
            with open(filepath, "r", encoding="utf-8") as f:
                content = f.read()
        except (UnicodeDecodeError, OSError):
            continue

        updated = (
            content
            .replace("flutter_chip_template", app_name)
            .replace("Chip Starter", display_name)
            .replace("com.example.flutter_chip_template", new_bundle_id)
            .replace("com.example.flutterChipTemplate", new_bundle_id)
        )

        if updated != content:
            with open(filepath, "w", encoding="utf-8") as f:
                f.write(updated)
PY

# Remove bootstrap script from the newly instantiated app repo (keeps template-only tooling out)
rm -f scripts/bootstrap.sh
rmdir scripts 2>/dev/null || true

# Resolve dependencies and format renamed imports
flutter pub get
dart format .

# Commit the initialization to main and push
git add -A
git commit -m "chore: bootstrap $APP_NAME from flutter_chip_template"
git push origin main

# Create fabian and chip branches/worktrees from main
cd "$TARGET_DIR"
git branch -f fabian main
git branch -f chip main
git push -u origin fabian chip

git worktree add fabian fabian
git worktree add chip chip

# Install dependencies in fabian and chip worktrees so analyzer/MCP work immediately
echo "==> Running flutter pub get in fabian and chip worktrees..."
(cd "$TARGET_DIR/fabian" && flutter pub get)
(cd "$TARGET_DIR/chip" && flutter pub get)

echo ""
echo "Bootstrap complete!"
echo "  Workspace root : $TARGET_DIR"
echo "  Main worktree  : $TARGET_DIR/main   (branch: main)"
echo "  Human worktree : $TARGET_DIR/fabian (branch: fabian)"
echo "  Agent worktree : $TARGET_DIR/chip   (branch: chip)"
echo ""
echo "Next step: cd $TARGET_DIR/chip && opencode"
