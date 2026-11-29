#!/bin/bash
# Remove a post (or a draft symlink) and regenerate everything derived from it.
set -e
md=$(basename "$1")
html=${md%.md}.html
echo deleting post $1
rm -vf "$1" "html/$html" "html/$html.gz"
rm -f index.db html/tag-*.html html/index.html html/feed.xml
make db
make
