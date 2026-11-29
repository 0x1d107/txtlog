#!/bin/bash
# Generate the RSS feed from the sqlite metadata index.
HOST="${HOST:-https://0x1d107.xyz}"
if [ -z "$TITLE" ]; then TITLE="0x1d107's txt.log"; fi

cat <<HDR
<rss version="2.0">
<channel>
	<title>${TITLE}</title>
	<link>${HOST}/feed.xml</link>
	<description>${TITLE}</description>
HDR

sqlite3 -readonly index.db "
select printf('<item>
	<title>%s</title>
	<link>${HOST}/%s</link>
	<pubDate>%s %s %s</pubDate>
	<description><![CDATA[%s]]></description>
	<guid>${HOST}/%s</guid>
</item>',
title,
replace(A.filename,'.md','.html'),
strftime('%d',trim(pdate)),
substr('JanFebMarAprMayJunJulAugSepOctNovDec', 1 + 3*strftime('%m',trim(pdate)), -3),
strftime('%Y %H:%M:%S GMT',trim(pdate)),
readfile('html/'||replace(A.filename,'.md','.html')),
replace(A.filename,'.md','.html')
)
from (select distinct filename from metadata) as A
left join (select filename,value as pdate from metadata where key='date') as B on A.filename = B.filename
left join (select filename,value as title from metadata where key='title') as C on A.filename = C.filename
ORDER BY pdate DESC;
"

cat <<FTR
</channel>
</rss>
FTR
