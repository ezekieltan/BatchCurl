#!/bin/bash

# === CONFIGURATION ===
URL_FILE="urls.txt"          # File containing URLs (one per line)
COOKIE_STRING=""             # Optional: set cookies here, e.g. "key=value; key2=value2"
OUTPUT_DIR="responses"       # Where to save responses

# === SETUP ===
mkdir -p "$OUTPUT_DIR"

# === MAIN LOOP ===
count=1
while IFS= read -r url; do
    # Skip empty or commented lines
    [[ -z "$url" || "$url" =~ ^# ]] && continue

    echo "Fetching: $url"

    # Generate file names based on the count
    curl_output_file="${OUTPUT_DIR}/curl_output_${count}.txt"

    # Perform curl with -s (silent) and -D (dump headers) to capture the response without connection info
    if [[ -n "$COOKIE_STRING" ]]; then
        # Use -s to avoid the download progress, -D to capture headers to the file
        curl -s -D "$curl_output_file" --cookie "$COOKIE_STRING" "$url" -o temp_body.txt
    else
        # Use -s to avoid the download progress, -D to capture headers to the file
        curl -s -D "$curl_output_file" "$url" -o temp_body.txt
    fi

    # Append the body content from temp_body.txt to the curl output
    cat temp_body.txt >> "$curl_output_file"

    # Clean up the temporary body file
    rm temp_body.txt

    echo "Full curl output saved to: $curl_output_file"

    ((count++))
done < "$URL_FILE"
