#!/bin/bash
SCRIPT=$(basename $1)
cat << HDR
<html>
	<head>
		<title> $SCRIPT </title>
		<link rel="stylesheet" href="../style.css" />
	</head>
<body>
<h1> $SCRIPT </h1>
<div id="desc">
$(grep -Eo '[@]desc .*' $1|cut -d' ' -f2-)
</div>
<div id="btns">
<a href="$SCRIPT">[raw]</a>
</div>
<hr/>
HDR
source-highlight -i $1 -n -f xhtml-css
cat <<FTR
</body>
</html>
FTR
