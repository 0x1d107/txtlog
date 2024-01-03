#!/bin/bash

cd $PWD
md=$(basename $1)
html=${md%.md}.html
rm -f $1 html/$html lazyfeed/*.$html.idx.html lazyfeed/*.$html.item.xml
find -L lazyfeed/tags -type l -delete
find lazyfeed/tags -type d -empty -delete
rm -f html/tag-*.html
touch bin/mkindex.sh
touch bin/mkfeed.sh
make
