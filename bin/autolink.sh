#!/bin/bash
cat $1
echo
grep -o '\[\([a-zA-Z0-9_]\+\)\.md\]' $1| sed 's|\[\([a-zA-Z0-9_]\+\)\.md\]|[\1.md]: \1.html|g' 
