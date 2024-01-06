all:
	make -C ..
open: all
	-xdg-open "`readlink -f ../html/notes/index.html`"
	-open -a Safari "`readlink -f ../html/notes/index.html`"
.PHONY: all open
