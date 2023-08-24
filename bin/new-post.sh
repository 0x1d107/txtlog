#!/bin/bash
TITLE="$*"
SLUG=$(echo -n "$TITLE"|tr '[:upper:] ' '[:lower:]-')
mkdir -p drafts
cat > drafts/$SLUG.md <<POST
title: $TITLE
date: $(date +"%Y-%m-%d")
tags:

# $TITLE

POST
$EDITOR drafts/$SLUG.md
