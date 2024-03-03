md=$(wildcard posts/*.md)
draft_md=$(wildcard drafts/*.md)
draft_pages=$(patsubst drafts/%.md,drafts/%.html,$(draft_md))
pages=$(patsubst posts/%.md,html/%.html,$(md))
mdnotes=$(wildcard notes/*.md)
notes=$(patsubst notes/%.md,html/notes/%.html,$(mdnotes))
gzip=$(patsubst html/%.html,html/%.html.gz,$(pages))
styles=$(wildcard *.css)
misc=$(wildcard *.xml) $(wildcard *.xsl) $(wildcard *.js) $(wildcard static/*) robots.txt favicon.ico
all:html/index.html.gz html/feed.xml.gz $(gzip) $(notes) $(draft_pages)

drafts/%.html:drafts/%.md bin/itex2MML
	lowdown -s --parse-math -mcss=../static/style.css -thtml $<  | bash bin/proc.sh > $@

html/index.html:bin/mkindex.sh README $(pages) $(styles) $(misc) | html
	bash bin/mkindex.sh > $@
	bash bin/mktags.sh
	cp -a $(styles) $(misc) html/
html/feed.xml:bin/mkfeed.sh $(pages) | html
	bash bin/mkfeed.sh > $@

html:
	mkdir -p html
html/notes: | html
	mkdir -p $@
html/notes/%.html: notes/%.md | html/notes
	bash bin/autolink.sh $< | lowdown -s --parse-math -mcss=../style.css -mtitle=$$(basename $<) -thtml | bash bin/proc.sh > $@
html/%.html:posts/%.md bin/itex2MML | html
	lowdown -s --parse-math -mcss=style.css -thtml $<  | bash bin/proc.sh > $@
	bash bin/lazyidx.sh $<
	bash bin/lazyfeed.sh $<
html/%.html.gz: html/%.html | html
	gzip -fk $<
html/%.xml.gz: html/%.xml | html
	gzip -fk $<


bin/itex2MML:
	make -C bin/itex-src itex2MML
	ln bin/itex-src/itex2MML bin/itex2MML

open:all
	-xdg-open html/index.html
	-open -a Safari html/index.html
publish: 
	bash bin/unlink-drafts.sh
	git checkout master
	make all
	git add $(md) $(mdnotes) $(styles)
	-git commit -am "published"
	git push
	cp -a $(styles) $(misc) html/
	rsync -avzu --delete --progress --rsh='ssh -i ~/.ssh/vultr_id_ed25519' html/ root@vultr:/var/www/html/
clean:
	rm -rvf html lazyfeed drafts/*.html
.PHONY: clean publish open drafts
