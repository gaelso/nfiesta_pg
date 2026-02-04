#!/bin/bash
# Local helper script (git-ignored)
# Restores x86_64 expected outputs from git
#
# Usage: ./restore-x86-expected.sh

set -e

echo "Restoring x86_64 expected outputs from git..."
git checkout expected/

echo "Done! expected/ directory restored to x86_64 version from git."
