#!/usr/bin/env bash
# Fetches the sample datasheet for 00_rag_fundamentals.ipynb.
# Not committed to the repo (manufacturer datasheet, redistribution unclear) —
# run this instead.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
curl -sL -o lm317.pdf "https://www.ti.com/lit/ds/symlink/lm317.pdf"
echo "Saved to notebooks/data/lm317.pdf"
