#!/bin/bash

md=$(basename $1)
html=${md%.md}.html
rm -f $1 html/$html lazyfeed/*.$html.idx.html lazyfeed/*.$html.item.xml
find lazyfeed/tags -xtype l -delete
find lazyfeed/tags -type d -empty -delete
rm -f html/tag-*.html
touch bin/mkindex.sh
touch bin/mkfeed.sh
make
