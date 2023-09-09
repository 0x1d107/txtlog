#!/bin/bash
HOST="https://0x1d107.xyz"
TITLE="Blog feed"
md="$(basename $1)"
html=${md%.md}.html
xdate=$(lowdown -Xdate $1)
pubdate=$(date --date=$xdate -Ru)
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
