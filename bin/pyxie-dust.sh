#!/bin/bash
IFS=''
STATE=""
SRCLANG="txt"
if which xmlstarlet 1>/dev/null 2>/dev/null
then
    function xml {
        xmlstarlet $@
    }
fi
while read -r LINE
do
case $STATE in
    '')
        [ "$LINE" != '(pre' ]&&echo "$LINE"
        ;;
esac
case $LINE in
    '(pre')
        STATE='pre'
        ;;
    '(code')
        if [ "$STATE" = 'pre' ]
        then
            STATE='code'
            TMP="$(mktemp /tmp/pyxiehilite.XXXXXX)"
            echo -n > $TMP 
        else
            STATE='inline'
        fi
        ;;
    ')code')
        if [ "$STATE" = 'code' ]
        then
            STATE='pre'
xml depyx $TMP|xml unesc| source-highlight -s $SRCLANG  -f xhtml-css|\
    sed 's/\&/\&amp;/g;s/\$/\&amp;#36;/g;s/\\/\&amp;#92;/g;'|xml pyx|sed '/^C/d'
            SRCLANG='txt'
            rm $TMP
            unset TMP
        elif [ "$STATE" = 'inline' ]
        then
            STATE=''
            echo ')code'
        fi
        ;;
    ')pre')
        if [ "$STATE" = 'pre' ]
        then
            STATE=''
        fi
        ;;
    "Aclass language-"*)
        SRCLANG=${LINE##*-}
        ;;
    -*)
            if [ "$STATE" = "code" ]
            then
                echo "$LINE" >> $TMP
            elif [ "$STATE" = "inline" ]
            then
                echo "$LINE" | sed 's/\&/\&amp;/g;s/\$/\&#36;/g;s/\\\\/\&#92;/g;'
            fi
        ;;

esac
done
