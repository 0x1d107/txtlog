if which xmlstarlet 1>/dev/null 2>/dev/null
then
    function xml {
        xmlstarlet $@
    }
fi
xml pyx |bash bin/pyxie-dust.sh |xml depyx  | xml unesc| bin/itex2MML --forbid-markup
