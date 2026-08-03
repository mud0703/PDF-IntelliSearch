#!/usr/bin/env bash
# Fetches the sample PDFs for 00_rag_fundamentals.ipynb and
# 01_colpali_retrieval_check.ipynb (M0/M1 baselines).
# Not committed to the repo (manufacturer datasheets, redistribution unclear) —
# run this instead.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

curl -sL -o lm317.pdf "https://www.ti.com/lit/ds/symlink/lm317.pdf"
echo "Saved to notebooks/data/lm317.pdf"

curl -sL -o acs580_technical_ebook.pdf \
    "https://library.e.abb.com/public/e670a466d31e469a80e653b759f40091/ACS580_technical_eBook_3AUA0000197173%20RevB_EN.pdf"
echo "Saved to notebooks/data/acs580_technical_ebook.pdf"

curl -sL -o re18350-50.pdf \
    "https://apps.boschrexroth.com/products/compact-hydraulics/ch-catalog/pdf/RE18350-50.pdf"
echo "Saved to notebooks/data/re18350-50.pdf"
