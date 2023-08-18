md=$(wildcard posts/*.md)
pages=$(patsubst posts/%.md,html/%.html,$(md))
styles=$(wildcard *.css)
misc=$(wildcard *.xml) $(wildcard *.xsl) $(wildcard *.js) $(wildcard static/*) robots.txt favicon.ico vendor/ 
all:html/index.html html/feed.xml $(pages)

html/index.html:bin/mkindex.sh README $(pages) $(styles) $(misc)
	bash bin/mkindex.sh > $@
	bash bin/mktags.sh
	cp -r $(styles) $(misc) html/
html/feed.xml:bin/mkfeed.sh $(pages)
	bash bin/mkfeed.sh > $@

html/%.html:posts/%.md bin/itex2MML
	mkdir -p html
	lowdown -s --parse-math -mcss=style.css -thtml $<  | bash bin/proc.sh > $@
	bash bin/lazyidx.sh $<
	bash bin/lazyfeed.sh $<

bin/itex2MML:
	make -C bin/itex-src itex2MML
	ln bin/itex-src/itex2MML bin/itex2MML

publish: all
	#git add *.md
	#git commit -am 'edit articles'
	#git push
	cp -r $(styles) $(misc) html/
	rsync -avzu --delete --progress --rsh='ssh -i ~/.ssh/vultr_id_ed25519' html/ root@vultr:/var/www/html/
clean:
	rm -rvf html lazyfeed
.PHONY: clean publish
