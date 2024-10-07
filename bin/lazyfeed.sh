#!/bin/bash
HOST="https://0x1d107.xyz"
TITLE="Blog feed"
md="$(basename $1)"
html=${md%.md}.html
xdate=$(lowdown -Xdate $1)
if date --date="$xdate" > /dev/null 2> /dev/null
then
	pubdate=$(date --date="$xdate" -Ru)
else
	pubdate=$(date -Rju -f "%Y-%m-%d" "$xdate")
fi
mkdir -p lazyfeed

cat > "lazyfeed/${xdate}.${html}.item.xml" << ITM 
	<item>
		<title>$(lowdown -Xtitle $1)</title>
		<link>${HOST}/${html}</link>
		<description><![CDATA[$(awk -vRS= 'NR==2' $1|sed "/^# /d"|lowdown)]]></description>
		<pubDate>${pubdate}</pubDate>
		<guid>${HOST}/${html}</guid>
	</item>
ITM
