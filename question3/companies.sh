#!/usr/bin/env bash
# =============================================================================
# S&P 500 Companies Data Processor
# Author: Sanket Patil
# Description: Fetches S&P 500 constituents CSV, extracts Company Name, Location,
#              and Founding Year, sorts by Founding Year, and displays formatted table.
# Usage: ./companies.sh <DATASET_URL>
# =============================================================================

set -e

# -----------------------------------------------------------------------------
# 1. Input Validation
# -----------------------------------------------------------------------------
if [ -z "$1" ]; then
    echo "Error: Missing dataset URL argument." >&2
    echo "Usage: $0 <DATASET_URL>" >&2
    echo "Example: $0 \"https://raw.githubusercontent.com/datasets/s-and-p-500-companies/main/data/constituents.csv\"" >&2
    exit 1
fi

DATASET_URL="$1"

# -----------------------------------------------------------------------------
# 2. Data Retrieval (curl or wget fallback)
# -----------------------------------------------------------------------------
TEMP_CSV=$(mktemp)
trap 'rm -f "$TEMP_CSV"' EXIT

echo "Downloading dataset from: $DATASET_URL..." >&2

if command -v curl >/dev/null 2>&1; then
    if ! curl -sSL "$DATASET_URL" -o "$TEMP_CSV"; then
        echo "Error: Failed to download dataset using curl." >&2
        exit 1
    fi
elif command -v wget >/dev/null 2>&1; then
    if ! wget -qO "$TEMP_CSV" "$DATASET_URL"; then
        echo "Error: Failed to download dataset using wget." >&2
        exit 1
    fi
else
    echo "Error: Neither 'curl' nor 'wget' is available on this system." >&2
    exit 1
fi

if [ ! -s "$TEMP_CSV" ]; then
    echo "Error: Downloaded dataset is empty." >&2
    exit 1
fi

# -----------------------------------------------------------------------------
# 3. CSV Parsing, Year Extraction, Sorting & Output Formatting
# -----------------------------------------------------------------------------
# We use AWK with FPAT to parse CSV fields that contain quotes or commas.
# CSV Schema: Symbol(1), Security(2), GICS Sector(3), GICS Sub-Industry(4),
#             Headquarters Location(5), Date added(6), CIK(7), Founded(8)

awk -F',' '
BEGIN {
    # FPAT pattern matches unquoted fields or quoted string fields
    FPAT = "([^,]+)|(\"[^\"]+\")"
}
NR > 1 {
    name = $2
    location = $5
    founded_raw = $8

    # Trim leading and trailing double quotes
    gsub(/^"|"$/, "", name)
    gsub(/^"|"$/, "", location)
    gsub(/^"|"$/, "", founded_raw)

    # Extract 4-digit founding year using regex
    year = ""
    if (match(founded_raw, /[0-9]{4}/)) {
        year = substr(founded_raw, RSTART, RLENGTH)
    } else {
        year = "N/A"
    }

    if (name != "" && location != "") {
        printf "%s\t%s\t%s\n", year, name, location
    }
}' "$TEMP_CSV" | sort -t $'\t' -k1,1n | awk -F'\t' '
BEGIN {
    printf "\n%-15s | %-45s | %-35s\n", "FOUNDING YEAR", "COMPANY NAME", "HEADQUARTERS LOCATION"
    printf "%-15s-+-%-45s-+-%-35s\n", "---------------", "---------------------------------------------", "-----------------------------------"
}
{
    printf "%-15s | %-45s | %-35s\n", $1, $2, $3
}
END {
    printf "%-15s-+-%-45s-+-%-35s\n\n", "---------------", "---------------------------------------------", "-----------------------------------"
}'
