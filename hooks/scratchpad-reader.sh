#!/usr/bin/env bash
# scratchpad-reader.sh — Read 2-3 random entries from a voice's scratchpad
# Usage: scratchpad-reader.sh <scratchpad-file> [count]
# Returns random entries separated by ---
# If the scratchpad has fewer entries than requested, returns all of them.

set -euo pipefail

SCRATCHPAD="${1:?Usage: scratchpad-reader.sh <scratchpad-file> [count]}"
COUNT="${2:-0}"  # 0 means random 2-3

if [[ ! -f "$SCRATCHPAD" ]]; then
    echo "(empty scratchpad)"
    exit 0
fi

# Extract entries: split on lines that are exactly '---'
# Skip the header (everything before the first ---)
entries=()
current_entry=""
past_header=false

while IFS= read -r line; do
    if [[ "$line" == "---" ]]; then
        if $past_header && [[ -n "${current_entry// /}" ]]; then
            entries+=("$current_entry")
        fi
        past_header=true
        current_entry=""
    else
        if $past_header; then
            current_entry="${current_entry}${line}
"
        fi
    fi
done < "$SCRATCHPAD"

# Capture the last entry if file doesn't end with ---
if $past_header && [[ -n "${current_entry// /}" ]]; then
    entries+=("$current_entry")
fi

num_entries=${#entries[@]}

if [[ $num_entries -eq 0 ]]; then
    echo "(empty scratchpad)"
    exit 0
fi

# Determine how many to pick
if [[ $COUNT -eq 0 ]]; then
    # Random 2 or 3
    COUNT=$(( (RANDOM % 2) + 2 ))
fi

# Cap at available entries
if [[ $COUNT -gt $num_entries ]]; then
    COUNT=$num_entries
fi

# Pick random indices without replacement
indices=()
available=()
for ((i=0; i<num_entries; i++)); do
    available+=($i)
done

for ((i=0; i<COUNT; i++)); do
    remaining=${#available[@]}
    pick=$(( RANDOM % remaining ))
    indices+=("${available[$pick]}")
    # Remove picked index
    available=("${available[@]:0:$pick}" "${available[@]:$((pick+1))}")
done

# Output the selected entries
first=true
for idx in "${indices[@]}"; do
    if $first; then
        first=false
    else
        echo "---"
    fi
    echo "${entries[$idx]}"
done
