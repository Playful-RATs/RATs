#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_DIR="$(cd "$ROOT_DIR/.." && pwd)"
THIRD_PARTY_DIR="$ROOT_DIR/capx/third_party"

link_pinned_submodule() {
  local name="$1"
  local path="$THIRD_PARTY_DIR/$name"
  local submodule="rats/third_party/$name"
  local expected
  expected="$(git -C "$REPO_DIR" rev-parse "HEAD:$submodule")"

  if [[ -e "$path" ]]; then
    if [[ "$(git -C "$path" rev-parse HEAD)" != "$expected" ]]; then
      echo "Version mismatch: $path must use $expected. Move it aside and rerun setup." >&2
      exit 1
    fi
    echo "exists: $path ($expected)"
    return
  fi

  git -C "$REPO_DIR" submodule update --init --depth 1 -- "$submodule"
  mkdir -p "$(dirname "$path")"
  ln -s "$REPO_DIR/$submodule" "$path"
}

clone_if_missing() {
  local path="$1"
  local url="$2"
  local branch="${3:-}"

  if [[ -e "$path" ]]; then
    echo "exists: $path"
    return
  fi

  mkdir -p "$(dirname "$path")"
  if [[ -n "$branch" ]]; then
    git clone --depth 1 --branch "$branch" "$url" "$path"
  else
    git clone --depth 1 "$url" "$path"
  fi
}

link_pinned_submodule LIBERO-PRO
clone_if_missing "$THIRD_PARTY_DIR/verl" "https://github.com/Max-Fu/verl.git"
link_pinned_submodule robosuite
link_pinned_submodule contact_graspnet_pytorch
link_pinned_submodule libero_dependencies/robosuite
link_pinned_submodule sam3
link_pinned_submodule curobo
clone_if_missing "$THIRD_PARTY_DIR/b1k" "https://github.com/qingh097/b1k.git"

echo "Third-party checkout complete."
