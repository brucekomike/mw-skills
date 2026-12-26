#!/usr/bin/env bash
# wiki-parse - expand templates and parser functions from a wiki page
#
# Usage:
#   wiki-parse.sh <page-name>
#
# Reads the page's raw wikitext, sends it through MediaWiki's
# action=expandtemplates API, and prints the expanded wikitext. This is useful
# for inspecting Template: and Module: pages or pages containing DPL queries.

if [ "${BASH_VERSINFO[0]:-0}" -lt 4 ]; then
  for _b in /opt/homebrew/bin/bash /usr/local/bin/bash; do
    [ -x "$_b" ] && exec "$_b" "$0" "$@"
  done
  echo "wiki-parse: Bash 4+ required (found ${BASH_VERSION:-unknown})" >&2
  exit 1
fi
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <page-name>" >&2
  exit 1
fi

PAGE="$1"

# Load configuration and shared helpers.
source "$(dirname "$0")/lib.sh"

CONTENT=$(mw-read-page-source "$PAGE")
if [[ -z "$CONTENT" || "$CONTENT" == "null" ]]; then
  echo "Page not found or empty: $PAGE" >&2
  exit 1
fi

RESULT=$(mw-expand-wikitext "$CONTENT")
if [[ -z "$RESULT" || "$RESULT" == "null" ]]; then
  echo "Could not parse page: $PAGE" >&2
  exit 1
fi

printf '%s\n' "$RESULT"
