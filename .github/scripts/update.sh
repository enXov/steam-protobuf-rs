#!/usr/bin/env bash
set -euo pipefail

# ─── steam-protobuf-rs — Update Dependencies ──────────────────────────────────
# Updates all Rust dependencies to their latest versions, including major
# version bumps (`cargo upgrade --incompatible` updates Cargo.toml constraints,
# `cargo update` refreshes Cargo.lock to match).
# Then verifies formatting, Clippy lints (`-D warnings`), tests (both default
# and `--features steam-language`), and crate packaging.
#
# Exits non-zero on any failure so CI stops before publishing and notifies the
# repository owner.
#
# Usage (local):
#   ./.github/scripts/update.sh
# ─────────────────────────────────────────────────────────────────────────────

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT_DIR"

echo "╭──────────────────────────────────────────╮"
echo "│  Updating crate dependencies             │"
echo "╰──────────────────────────────────────────╯"
echo ""

if ! cargo upgrade --version >/dev/null 2>&1; then
  echo "error: 'cargo-upgrade' is not installed. Run: cargo install cargo-edit" >&2
  exit 1
fi

echo "→ Upgrading Rust crates..."
cargo upgrade --incompatible
cargo update
echo "  ✓ crates upgraded"
echo ""

echo "→ Verifying Rust formatting..."
cargo fmt --check
echo "  ✓ cargo fmt passes"
echo ""

echo "→ Verifying Rust lints (default)..."
cargo clippy --all-targets -- -D warnings
echo "  ✓ default clippy passes"
echo ""

echo "→ Verifying Rust lints (steam-language)..."
cargo clippy --all-targets --features steam-language -- -D warnings
echo "  ✓ steam-language clippy passes"
echo ""

echo "→ Running Rust tests (default)..."
cargo test
echo "  ✓ default tests pass"
echo ""

echo "→ Running Rust tests (steam-language)..."
cargo test --features steam-language
echo "  ✓ steam-language tests pass"
echo ""

echo "→ Verifying crate package..."
cargo package --allow-dirty
echo "  ✓ cargo package passes"
echo ""

echo "╭──────────────────────────────────────────╮"
echo "│  All dependencies updated and verified!  │"
echo "╰──────────────────────────────────────────╯"
