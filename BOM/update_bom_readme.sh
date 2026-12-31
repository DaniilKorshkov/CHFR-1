#!/bin/bash

# The script creates BOM/README.md by concatenating the content 
# of conventions.md and BOM/BOM.ods spreadsheet (as a Markdown table).

# Paths relative to the script location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONVENTIONS="$SCRIPT_DIR/conventions.md"
ODS_FILE="$SCRIPT_DIR/BOM.ods"
OUTPUT="$SCRIPT_DIR/README.md"

# Check if files exist
if [ ! -f "$CONVENTIONS" ]; then
    echo "Error: $CONVENTIONS not found."
    exit 1
fi

if [ ! -f "$ODS_FILE" ]; then
    echo "Error: $ODS_FILE not found."
    exit 1
fi

# Create a temporary directory for conversion
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

echo "Converting $ODS_FILE to CSV..."
libreoffice --headless --convert-to csv "$ODS_FILE" --outdir "$TEMP_DIR"

# LibreOffice outputs the CSV with the same base name as the ODS file
# e.g., BOM.ods -> BOM.csv
CONVERTED_CSV="$TEMP_DIR/BOM.csv"

if [ ! -f "$CONVERTED_CSV" ]; then
    echo "Error: Conversion failed. Could not find $CONVERTED_CSV"
    exit 1
fi

echo "Generating $OUTPUT..."

# 1. Copy conventions.md to the output file
cat "$CONVENTIONS" > "$OUTPUT"

# 2. Add a newline for spacing
echo "" >> "$OUTPUT"

# 3. Append the BOM table from the CSV
# Use awk to transform CSV to a Markdown table
awk -F',' '
{
    printf "|";
    for (i = 1; i <= NF; i++) {
        # Remove potential carriage returns and trim whitespace
        gsub(/\r/, "", $i);
        printf " %s |", $i;
    }
    print "";
    if (NR == 1) {
        printf "|";
        for (i = 1; i <= NF; i++) {
            printf "---|";
        }
        print "";
    }
}
' "$CONVERTED_CSV" >> "$OUTPUT"

echo "Successfully created $OUTPUT"
