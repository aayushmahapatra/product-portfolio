#!/bin/sh
# Publish website/ to the gh-pages branch, which GitHub Pages serves.
set -e
cd "$(dirname "$0")"
git push origin "$(git subtree split --prefix website HEAD)":refs/heads/gh-pages --force
