#!/bin/bash
cd posts
ln -fsv ../drafts/*.md .
cd ..
make
