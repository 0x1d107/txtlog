#!/bin/bash
cat $1
echo
grep -Eo '\[([a-zA-Z0-9_]+)\.md\]' $1| sed -E 's|\[([a-zA-Z0-9_]+)\.md\]|[\1.md]: \1.html|g' 
