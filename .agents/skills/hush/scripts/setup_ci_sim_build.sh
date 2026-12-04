#!/usr/bin/env bash
set -euo pipefail

# Install the GitHub Actions iOS Simulator build workflow into a target repository.
# Usage: setup_ci_sim_build.sh [target-repo-dir] [--force]

target_dir="."
force=false

for arg in "$@"; do
  case "$arg" in
    -h|--help)
      echo "Usage: $(basename "$0") [target-repo-dir] [--force]"
      echo "Copies the macOS GitHub Actions iOS Simulator workflow into <target-repo-dir>/.github/workflows/ios-simulator-build.yml."
      exit 0
      ;;
    --force)
      force=true
      ;;
    *)
      target_dir="$arg"
      ;;
  esac
done

if [[ ! -d "$target_dir" ]]; then
  echo "ERROR: Target directory '$target_dir' does not exist." >&2
  exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
template_path="$script_dir/../resources/build-ios-simulator.yml"
if [[ ! -f "$template_path" ]]; then
  echo "ERROR: Workflow template not found at '$template_path'." >&2
  exit 1
fi

dest_dir="$target_dir/.github/workflows"
dest_file="$dest_dir/ios-simulator-build.yml"

if [[ -f "$dest_file" && "$force" != true ]]; then
  echo "ERROR: '$dest_file' already exists. Pass --force to overwrite." >&2
  exit 1
fi

mkdir -p "$dest_dir"
cp "$template_path" "$dest_file"

echo "Installed workflow: $dest_file"
echo "Next steps:"
echo "  1. Commit and push '$dest_file' to GitHub."
echo "  2. Run 'gh workflow run ios-simulator-build.yml' (or trigger from the Actions tab)."
echo "  3. Download the 'ios-simulator-app' zip artifact for your cloud simulator."
