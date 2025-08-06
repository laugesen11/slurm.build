#!/bin/bash

#set -e

usage() {
    echo "Usage: $0 -v <binary_version> [-o <output_location>] [-n <output_name>] [-x]"
    echo "  -v  Binary version (required), e.g., 23.02.5"
    echo "  -o  Output directory (default: /tmp)"
    echo "  -n  Output filename (default: same as on site)"
    echo "  -x  Extract the tarball after download"
    exit 1
}

# Defaults
OUTPUT_DIR="/tmp"
EXTRACT=false
BINARY_VERSION=""
OUTPUT_NAME=""

while getopts ":v:o:n:x" opt; do
    case $opt in
        v) BINARY_VERSION="$OPTARG" ;;
        o) OUTPUT_DIR="$OPTARG" ;;
        n) OUTPUT_NAME="$OPTARG" ;;
        x) EXTRACT=true ;;
        \?) echo "Invalid option: -$OPTARG" >&2; usage ;;
        :) echo "Option -$OPTARG requires an argument." >&2; usage ;;
    esac
done

if [[ -z "$BINARY_VERSION" ]]; then
    echo "Binary version is required."
    usage
fi

BINARY_FILENAME="slurm-${BINARY_VERSION}.tar.bz2"
DOWNLOAD_URL="https://download.schedmd.com/slurm/${BINARY_FILENAME}"
#https://download.schedmd.com/slurm/slurm-24.05.8.tar.bz2
if [[ -z "$OUTPUT_NAME" ]]; then
    OUTPUT_NAME="$BINARY_FILENAME"
fi

# Ensure output directory exists
if [[ ! -d "$OUTPUT_DIR" ]]; then
    mkdir -p "$OUTPUT_DIR" 2>/dev/null || { echo "Failed to create directory $OUTPUT_DIR"; exit 2; }
fi

OUTPUT_PATH="${OUTPUT_DIR}/${OUTPUT_NAME}"

# Check if URL exists
echo "Checking if binary exists at $DOWNLOAD_URL..."
if ! curl --head --silent --fail "$DOWNLOAD_URL" > /dev/null; then
    echo "Binary not found at $DOWNLOAD_URL"
    exit 3
fi

# Download the binary
echo "Downloading $DOWNLOAD_URL to $OUTPUT_PATH..."
if ! curl -L "$DOWNLOAD_URL" -o "$OUTPUT_PATH"; then
    echo "Failed to download $DOWNLOAD_URL"
    exit 4
fi

echo "Download successful."

# Extract if requested
if $EXTRACT; then
    echo "Extracting $OUTPUT_PATH to $OUTPUT_DIR..."
    if ! tar -xf "$OUTPUT_PATH" -C "$OUTPUT_DIR"; then
        echo "Failed to extract $OUTPUT_PATH"
        exit 5
    fi
    echo "Extraction complete."
fi

exit 0
