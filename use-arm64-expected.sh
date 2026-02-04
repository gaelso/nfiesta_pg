#!/bin/bash
# Local helper script (git-ignored) for ARM64 users
# Copies ARM64-specific expected outputs to expected/ directory
# 
# Usage: ./use-arm64-expected.sh

set -e

if [ ! -d "expected_arm64" ]; then
    echo "Error: expected_arm64/ directory not found"
    exit 1
fi

echo "Copying ARM64 expected outputs to expected/..."
cp -v expected_arm64/*.out expected/

echo "Done! You can now run 'make installcheck-all' and tests should pass on ARM64."
echo "Note: expected/ is tracked in git, but these changes are working directory only."
echo "To restore x86_64 outputs, run: git checkout expected/"
