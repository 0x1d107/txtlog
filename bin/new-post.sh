#!/bin/bash
TITLE="$*"
SLUG=$(echo -n "$TITLE"|tr '[:upper:] ' '[:lower:]-')
mkdir -p drafts
cat > $PWD/drafts/$SLUG.md <<POST
title: $TITLE
date: $(date +"%Y-%m-%d")
tags:

# $TITLE

POST
${EDITOR:-vim} $PWD/drafts/$SLUG.md
