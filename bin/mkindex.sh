#!/bin/bash
# Generate the front page from the sqlite metadata index.
BLGMD="${BLGMD:-blgmd/build/blgmd}"

# Make sure an empty index still produces a valid page.
if [ ! -f index.db ]; then
	sqlite3 index.db "CREATE TABLE IF NOT EXISTS metadata(filename TEXT, key TEXT, value TEXT, UNIQUE(filename,key));"
fi

cat <<HDR
<!DOCTYPE html>
<html>
<head>
	<meta charset="utf-8">
	<title> txt.log </title>
	<link rel="stylesheet" href="style.css" />
	<link rel="alternate" type="application/rss+xml" href="feed.xml" />
</head>
<body>
<h1> txt.log </h1>
<nav>
<a href="notes/index.html">Notes</a>
<a href="scripts/index.html">Scripts</a>
<a href="0x1d107.xml">Microblog</a>
<a href="https://git.0x1d107.xyz">Gitea</a>
<a href="contacts.html">About</a>
</nav>
$("$BLGMD" -N -i README)
<h2> Posts </h2>
HDR

sqlite3 -readonly -markdown index.db "
select date as Date, printf('[%s](%s)',title,replace(A.filename,'.md','.html')) as Title, tags as Tags
from (select distinct filename from metadata) as A
left join (select filename,value as date from metadata where key='date') as B on A.filename = B.filename
left join (select filename,value as title from metadata where key='title') as C on A.filename = C.filename
left join (
	with RECURSIVE split_tags(filename,tag,tail) as (
		select filename,'',value||',' from metadata where key='tags'
		UNION ALL SELECT filename,trim(substr(tail,0,instr(tail,','))),substr(tail,instr(tail,',')+1) from split_tags where tail != ''
	) select filename,group_concat(printf('[%s](tag-%s.html)',tag,tag),',') as tags from split_tags where tag != '' group by filename
) as D on A.filename = D.filename
ORDER BY date DESC;
" | "$BLGMD" -N

cat <<FTR
</body>
</html>
FTR
