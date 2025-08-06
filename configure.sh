#!/bin/bash

usage() {
  echo "Usage: $0 [--input-tar <file>] [--output-dir <dir>] [--output-subdir <name>] [--plugin-dir <dir>] [--version <ver>] [--debug]"
  exit 1
}

# Default values
OUTPUT_DIR="/tmp"
OUTPUT_SUBDIR="slurm-$(date '+%Y%m%d%H%M')"
PLUGIN_DIR=""
VERSION=""
MAKE_OPTS=""
REMOTE_TAR=""
INPUT_TAR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --input-tar)
      INPUT_TAR="$2"
      shift 2
      ;;
    --output-dir)
      OUTPUT_DIR="$2"
      shift 2
      ;;
    --output-subdir)
      OUTPUT_SUBDIR="$2"
      shift 2
      ;;
    --plugin-dir)
      PLUGIN_DIR="$2"
      shift 2
      ;;
    --version)
      VERSION="$2"
      shift 2
      ;;
    --debug)
      MAKE_OPTS="-n -f"
      shift 1
      ;;
    *)
      echo "Unknown argument: $1"
      usage
      ;;
  esac
done

# Validate input-tar
if [[ -z "$INPUT_TAR" ]]; then
  REMOTE_TAR=1
else
  if [[ "$INPUT_TAR" =~ \.tar(\.gz|\.bz2|\.xz)?$ ]] && [[ -f "$INPUT_TAR" ]]; then
    INPUT_TAR="$(realpath "$INPUT_TAR")"
  else
    echo "input-tar is not a tarfile or does not exist. Setting REMOTE_TAR=1"
    REMOTE_TAR=1
    INPUT_TAR=""
  fi
fi

# Disallow current directory for output
if [[ "$OUTPUT_DIR" == "." || "$OUTPUT_DIR" == "$(pwd)" ]]; then
  echo "Current directory is not allowed for output. Using /tmp."
  OUTPUT_DIR="/tmp"
fi

# Ensure output directory exists and is writable
if [[ ! -d "$OUTPUT_DIR" ]] || [[ ! -w "$OUTPUT_DIR" ]]; then
  echo "$OUTPUT_DIR is not writable or does not exist. Using /tmp."
  OUTPUT_DIR="/tmp"
fi

# plugin-dir defaults to output-dir
if [[ -z "$PLUGIN_DIR" ]]; then
  PLUGIN_DIR="$OUTPUT_DIR"
fi

# Version detection
if [[ -n "$REMOTE_TAR" ]]; then
  if [[ -z "$VERSION" ]]; then
    echo "Must specify --version when using remote tar."
    exit 1
  fi
else
  if [[ -z "$VERSION" ]]; then
    # Try to extract from tarfile name
    if [[ "$INPUT_TAR" =~ ([0-9]+\.[0-9]+\.[0-9]+) ]]; then
      VERSION="${BASH_REMATCH[1]}"
    else
      echo "Could not determine Slurm version from tarfile name. Please specify --version."
      exit 1
    fi
  fi
fi

# Export variables
export INPUT_TAR
export REMOTE_TAR
export OUTPUT_DIR
export OUTPUT_SUBDIR
export PLUGIN_DIR
export VERSION
export MAKE_OPTS

# Print values
echo "INPUT_TAR: $INPUT_TAR"
echo "REMOTE_TAR: $REMOTE_TAR"
echo "OUTPUT_DIR: $OUTPUT_DIR"
echo "OUTPUT_SUBDIR: $OUTPUT_SUBDIR"
echo "PLUGIN_DIR: $PLUGIN_DIR"
echo "VERSION: $VERSION"
echo "MAKE_OPTS: $MAKE_OPTS"
