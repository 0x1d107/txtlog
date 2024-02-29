#!/bin/bash

cd $PWD
echo deleting post $1
md=$(basename $1)
html=${md%.md}.html
rm -vf $1 html/$html html/$html.gz lazyfeed/*.$html.idx.html lazyfeed/*.$html.item.xml
find -L lazyfeed/tags -type l -delete
find lazyfeed/tags -type d -empty -delete
rm -vf html/tag-*.html
bin/mkindex.sh > html/index.html
bin/mkfeed.sh > html/feed.xml
bin/mktags.sh
make
