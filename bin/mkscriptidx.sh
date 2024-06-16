#!/bin/bash
cat << HDR
<html>
	<head>
		<title> scripts/ </title>
		<link rel="stylesheet" href="../style.css" />
	</head>
<body>
<h1> Scripts </h1>
<table id="scripts">
<thead><tr><th>Date</th><th>Title</th><th>Description</th></tr></thead>
<tbody>
HDR
for script in $(basename -a $(ls -t scripts/*))
do
echo "<tr><td style=\"white-space:nowrap;\">$(date -r scripts/$script +'%Y-%m-%d')</td><td><a href="$script.html">$script</a></td><td>$(grep -Eo '[@]desc .*' scripts/$script|cut -d' ' -f2-)</td>"
done
cat <<FTR
</tbody>
</table>
</body>
</html>
FTR
