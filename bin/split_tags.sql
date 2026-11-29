-- Create one HTML page per tag with a list of posts carrying that tag.
with RECURSIVE split_tags(filename,tag,tail) as (
	select filename,'',value||',' from metadata where key='tags'
	UNION ALL SELECT filename,trim(substr(tail,0,instr(tail,','))),substr(tail,instr(tail,',')+1) from split_tags where tail != ''
)
select writefile(
	'html/tag-'||tag||'.html',
	printf(
'<!DOCTYPE html>
<html>
<head>
	<meta charset="utf-8">
	<title>Posts tagged %s</title>
	<link rel="stylesheet" href="style.css" />
</head>
<body>
<h1>Posts tagged %s</h1>
<ul>
',tag,tag)
	|| group_concat(link,char(10))
	|| '</ul></body></html>'
)
from (
	select split_tags.tag as tag,
		printf('<li><a href="%s">%s</a></li>',replace(split_tags.filename,'.md','.html'),metadata.value) as link
	from split_tags
	left join metadata on split_tags.filename = metadata.filename and metadata.key = 'title'
	left join metadata as Mdate on split_tags.filename = Mdate.filename and Mdate.key = 'date'
	where tag != ''
	order by Mdate.value DESC
)
group by tag;
