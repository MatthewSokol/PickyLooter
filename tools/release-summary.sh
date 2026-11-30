#!/usr/bin/env bash
# What's left for you after the Release workflow uploads a tag: written to the run's summary page (and the log).
# CurseForge's API can't edit a project's description or its Images tab, so those stay manual; this says when
# they're needed. Usage (the workflow sets these): VERSION=0.0.2 TAG=v0.0.2 [CF_RELEASE_TYPE=beta] tools/release-summary.sh
set -u
# The previous plain release tag (vX.Y.Z only, no pre-release or candidate tags).
prev=$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' --exclude '*-*' "$TAG^" 2>/dev/null || true)
since=${prev:-"the start (this is the first upload)"}
changed() { [ -z "$prev" ] || ! git diff --quiet "$prev" "$TAG" -- "$@"; }
{
  echo "## PickyLooter $VERSION is uploaded"
  echo
  echo "CurseForge lists it as **${CF_RELEASE_TYPE:-beta}** and shows it Under Review until it's approved."
  echo "A full Release promotes this same file, with your go-ahead."
  echo
  if changed README.md; then
    echo "- **The README changed since $since:** update the CurseForge description to match (the project,"
    echo "  Description, Markdown, then Save). It's the README down to Developer notes."
  else
    echo "- The README is the same as at $since: nothing to update on the description."
  fi
  if changed docs/screenshots docs/logo.png; then
    echo "- **Images changed since $since:** upload them on the project's Images tab (logo: the avatar)."
  fi
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
