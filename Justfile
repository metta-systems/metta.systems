ALL_TAGS := `awk -F '\n' 'BEGIN { ORS = " " } { print "\"" $0 "\"" }' ALL-TAGS`
DATE_SLUG := `date "+%Y-%m-%d-"`
DATE_FULL := `date -u +'%Y-%m-%dT%H:%M:%SZ'`

# Run the local development server with all drafts visible
local: _sagys
	sagys dev --drafts

# Build and publish the site
blog:
	sagys
	rsync -avx --delete --exclude .DS_Store dist metta-website@motoko:/web/systems/metta/www/htdocs

_make-new WHERE TYPE SLUG DATE_SLUG:
    cat {{justfile_dir()}}/new-post.md | \
        sed -e 's/TAGS/{{ALL_TAGS}}/' \
            -e 's/TYPE/{{TYPE}}/' \
            -e 's/TITLE/{{SLUG}}/' \
            -e 's/DATE/{{DATE_FULL}}/' > {{justfile_dir()}}/content/{{WHERE}}/{{DATE_SLUG}}{{SLUG}}.md

# Create a new blog post
new-post SLUG: (_make-new 'journal' 'post' SLUG DATE_SLUG)
    @echo Created new post content/journal/{{DATE_SLUG}}{{SLUG}}.md

# Create a new blog link
new-link SLUG: (_make-new 'journal' 'link' SLUG DATE_SLUG)
    @echo Created new link post content/journal/{{DATE_SLUG}}{{SLUG}}.md

# Create a new blog quote
new-quote SLUG: (_make-new 'journal' 'quote' SLUG DATE_SLUG)
    @echo Created new quote post content/journal/{{DATE_SLUG}}{{SLUG}}.md

# Create a new note in notes section
new-note SLUG: (_make-new 'notes' 'note' SLUG '')
    @echo Created new note content/notes/{{SLUG}}.md

_sagys:
  which sagys || cargo binstall sagys
