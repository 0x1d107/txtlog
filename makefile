md=$(wildcard posts/*.md)
pages=$(patsubst posts/%.md,html/%.html,$(md))

draft_md=$(wildcard drafts/*.md)
draft_pages=$(patsubst drafts/%.md,drafts/%.html,$(draft_md))

mdnotes=$(wildcard notes/*.md)
notes=$(patsubst notes/%.md,html/notes/%.html,$(mdnotes))

scripts_src=$(wildcard scripts/*)
scripts_html= $(patsubst scripts/%,html/scripts/%.html,$(scripts_src)) html/scripts/index.html

all_html=$(pages) $(notes) $(scripts_html)
gzip=$(patsubst %.html,%.html.gz, $(all_html))
styles=$(wildcard *.css)
misc=$(wildcard *.xml) $(wildcard *.xsl) $(wildcard *.js) $(wildcard static/*) robots.txt favicon.ico

# blgmd: custom markdown processor, built out of the submodule.
# Initialize its nested dependencies once with:
#   git submodule update --init --recursive
BLGMD=blgmd/build/blgmd
BLGMD_SRC=$(wildcard blgmd/*.cpp blgmd/*.c blgmd/*.h blgmd/itex-src/*)

POST_TMPL=templates/post.tmpl
NOTE_TMPL=templates/note.tmpl
DRAFT_TMPL=templates/draft.tmpl

all:html/index.html.gz html/feed.xml.gz $(gzip) $(draft_pages) $(all_html)

$(BLGMD): $(BLGMD_SRC)
	@if [ ! -f blgmd/meson.build ] || [ -z "$$(ls -A blgmd/subprojects/sqlitecpp 2>/dev/null)" ]; then \
		echo "blgmd: submodules are not initialized; run 'git submodule update --init --recursive'" >&2; \
		exit 1; \
	fi
	meson setup --reconfigure blgmd/build blgmd
	ninja -C blgmd/build

drafts/%.html:drafts/%.md $(BLGMD) $(DRAFT_TMPL) | drafts
	cd drafts && ../$(BLGMD) -i $(notdir $<) -o $(notdir $@) -t ../$(DRAFT_TMPL)

html:
	mkdir -p html/notes html/scripts
drafts:
	mkdir -p drafts

# Posts are rendered by blgmd. The -d flag records title/date/tags in index.db
# while the page is produced; filenames are stored without the posts/ prefix.
html/%.html:posts/%.md $(BLGMD) $(POST_TMPL) | html
	cd posts && ../$(BLGMD) -i $(notdir $<) -o ../$@ -d ../index.db -t ../$(POST_TMPL)

# Notes have no frontmatter. Inject a title, expand [note.md] links, then render.
html/notes/%.html: notes/%.md $(BLGMD) $(NOTE_TMPL) bin/autolink.sh | html
	{ printf 'title: %s\n\n' "$$(basename $(notdir $<) .md)"; bash bin/autolink.sh $<; } | $(BLGMD) -o $@ -t $(NOTE_TMPL)

# index.db is normally populated as a side effect of the post rules. This rule
# only runs when the database is missing (e.g. first build or after `make clean`).
index.db: $(BLGMD)
	@for f in $(md); do \
		(cd posts && ../$(BLGMD) -i $$(basename $$f) -d ../index.db -o /dev/null) || exit 1; \
	done

# Rebuild index.db from scratch. Use after deleting a post so stale rows go away.
db: $(BLGMD)
	rm -f index.db
	@for f in $(md); do \
		(cd posts && ../$(BLGMD) -i $$(basename $$f) -d ../index.db -o /dev/null) || exit 1; \
	done

html/index.html: index.db bin/mkindex.sh bin/split_tags.sql README $(pages) $(styles) $(misc) | html
	BLGMD="$(BLGMD)" bash bin/mkindex.sh > $@
	sqlite3 index.db < bin/split_tags.sql > /dev/null
	cp -a $(styles) $(misc) html/
html/feed.xml: index.db bin/mkfeed.sh $(pages) | html
	BLGMD="$(BLGMD)" bash bin/mkfeed.sh > $@

html/scripts/index.html:bin/mkscriptidx.sh $(scripts_src) | html
	bash bin/mkscriptidx.sh > $@
	cp -v scripts/* html/scripts/
html/scripts/%.html: scripts/% | html
	bash bin/mkscript.sh $< > $@
html/%.html.gz: html/%.html | html
	gzip -fk $<
html/%.xml.gz: html/%.xml | html
	gzip -fk $<


open:all
	-xdg-open html/index.html
	-flatpak-spawn --host xdg-open html/index.html
	-open -a Safari html/index.html
publish: all
	git add $(md) $(mdnotes) $(styles) templates bin/split_tags.sql
	-git commit -am "published"
	git push
	cp -a $(styles) $(misc) html/
	rsync -avzu --delete --progress --rsh='ssh -i ~/.ssh/vultr_id_ed25519' html/ root@vultr:/var/www/html/
clean:
	rm -rvf html lazyfeed drafts/*.html index.db
.PHONY: clean publish open drafts db
