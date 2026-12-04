#!/usr/bin/env bash

# Usage: ./new_project.sh "Project Title" [repo-url]
# repo-url defaults to https://github.com/nibtr/<slug>

set -e

TITLE="$1"

if [ -z "$TITLE" ]; then
  echo "Usage: $0 \"Project Title\" [repo-url]"
  exit 1
fi

OUTPUT_DIR=./src/content/projects
SLUG=$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g' | sed -E 's/^-|-$//g')
REPO="${2:-https://github.com/nibtr/${SLUG}}"
DATE=$(date +"%Y-%m-%dT%H:%M:%S%z")
FILENAME="${OUTPUT_DIR}/${SLUG}.md"

if [ -e "$FILENAME" ]; then
  echo "Error: $FILENAME already exists"
  exit 1
fi

cat <<EOF > "$FILENAME"
+++
title = "$TITLE"
description = ""
publishedDate = "$DATE"
repo = "$REPO"
# demo = ""
+++

EOF

echo "Created $FILENAME"
