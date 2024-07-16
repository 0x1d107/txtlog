#!/bin/bash
# @desc Simple task list utility.
TASKFILE=~/tasks.txt

show_tasks(){
	grep -n --color=always "^$(date --date="$1" -I)\|$" "$TASKFILE"
}
show_tasks_day(){
	grep -n --color=always "^$(date --date="$1" -I)" "$TASKFILE"
}

touch $TASKFILE
case $1 in
	x)
		sed -i "$2 d" "$TASKFILE"
		exit	
	;;
esac
if [ $# -eq 1 ]
then
	show_tasks_day "$1"
exit
fi
if [ $# -lt 2 ]
then
	show_tasks "today"
exit
fi
echo $(date --date="$1" -I) ${@:2} | sort -o "$TASKFILE" -m - "$TASKFILE"
show_tasks "$1"
