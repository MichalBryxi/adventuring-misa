# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

"Adventuring Míša" - a personal outdoor blog (trail running, hiking, T6 scrambles, Munros, gear reviews) at https://adventuring-misa.pudr.com. It is a [cowtent](https://github.com/vast-ch/cowtent-core) blog, started from cowtent-starter: this repo holds only the content and the settings. The platform (Ember app, build, themes) is `cowtent-core` (`~/vast/cowtent-core`), installed from its `main` branch on every build: there's no lockfile and nothing is pinned. A change the blog needs from the platform goes into cowtent-core, never here.

Netlify builds and hosts it. Its build files (`package.json` scripts, `.githooks`, `netlify.toml`, `.node-version`, `.gitignore`) are the starter's, as in a fresh fork: change them in cowtent-starter, not here. `pnpm build` runs `pnpm update cowtent-core && cowtent build`, which prerenders every page and fails if a post, page, photo or link didn't make it. The site's address comes from Netlify (its `URL`), so site/index.yaml has no `url:`.

## Commands

Node 24 + pnpm 10 (`.node-version`).

- `pnpm start` - dev server on http://localhost:4200, content edits reload live
- `pnpm build` - the site in `dist/`, checked
- `pnpm optimise [file or folder…]` - photos to AVIF, GPX files smaller (the pre-commit hook does it for what's committed)
- With a change in a local cowtent-core, run it from the core instead: `BLOG_CONTENT=~/pudr.com/adventuring-misa node bin/cowtent.mjs start` in `~/vast/cowtent-core`

## Content

- `site/index.yaml` - title, description, colour, theme; `site/menu.yaml` - the menu. `site/cover - ….jpg` - the sidebar photo, its alt text in its name; `site/favicon.svg` - the icon. `languages/en.yaml` - the names of the tags that don't read right as their words, and any of cowtent's words reworded.
- Every listed post has an `excerpt:` under its title, a sentence or two in my words, plain text (no Markdown; a link it needs goes in `references:`): the post's first paragraph on its page (a lead, larger than the story), so the story doesn't repeat it; also its card, its description when shared and the RSS feed (title, excerpt, cover, link; no story). The race rows (`listed: false`) need none.
- `posts/<date>-<slug>/index.md` - a post, its page `/post/<date>-<slug>`, drawn by `views/posts/index.yaml` (a post with `view: <name>` by `views/posts/<name>.yaml`). Cross-links to other posts are files, `../2021-06-07-an-teallach/index.md`, so they also work in Obsidian; from a page, `../../posts/<id>/index.md`.
- The gallery is the `gallery/` folder of a post: every photo in it, the file name is the caption (and the alt text), a leading number and ` - ` the order: `gallery/01 - Looking back at the serac.jpg`. The cover is the photo in it named `cover - <alt text>.avif`, no front matter for it; unnumbered, it sits in the gallery where it was taken (its capture time). The post view's `gallery:` and `cover:` (`files()` in `views/posts/index.yaml`) say so. No `?` or `#` in the names. Every photo is in `gallery/`, none inline in the text.
- A route: the GPX in the post's `routes/` folder, `routes/route.gpx` (several: `routes/01 - <description>.gpx`, the description its label), nothing to write in the text: the route on swisstopo's map above the gallery (MapLibre: it opens big, tilts into 3D on swisstopo's terrain, and a full-screen photo with GPS has "Show on the map"), its download link under the map (the post view's `map:`, `files()` in `views/posts/index.yaml`). The `points` with `latitude`/`longitude` get a pin on it, and every gallery photo (the cover too) with GPS in its EXIF a small photo on a pin, its tip where the photo was taken, that opens it in the gallery. No `## The route` section and no `![…](./routes/route.gpx)` embed in the text.
- Photos are committed as AVIF, still covering 1600×1200: cowtent-core's `cowtent optimise` does it: the pre-commit hook (`.githooks`, set by `pnpm install`) on every commit, or `pnpm optimise posts/<post>` on new JPG/PNG/HEIC photos. It keeps only their GPS and capture time (for the map pins and the gallery order), sends the originals to the Trash, updates the links in the post's Markdown and shrinks GPX tracks to 1500 points. The site serves photos made anew without EXIF, so the GPS stays in the repo's files only.
- Numbers about the trip go flat in the front matter, under title, date and tags: no `facts:` or `race:` block (location, country, region, grade, fun, rating 1-5, points as `{ name, altitude, link, latitude, longitude }` in order, distance in km, ascent in m, duration as h:mm[:ss], `references:` as label: URL, a race's type, price, winner, position, starters...; any other key is a row of its own, like `Parking:`). The post's `date` is the trip's or race's date. The facts table before the story is the date first, then every key but title, excerpt, tags, published, listed, width, view and points (the map's pins), in the order written, formatted as `site/data.yaml` says, then what's worked out from them (gradient, pace, percentile) and the `references:` last; don't write facts tables or Stats lists in the text. Country, region, grade, fun, rating, distance, ascent, gradient and time are the home's Filter by themselves (`filter:` of `views/lists/index.yaml`).
- What I did right and wrong is a checklist in the text, usually a `## Learnings` section after the story: `- [+] **What went well**` / `- [-] **What didn't**`, with the reason on the next line indented by two spaces.
- Tags are dasherised ids, optionally in one group: `munro`, `fun/type-3`, `t-grade/t6`, `country/scotland`. The rating is not a tag, it's `rating`. A race is a post tagged `race`: that puts it in the `races-all` and `races-statistics` views (the pages `/page/races-all` and `/page/races-statistics`, under the menu heading Races); its name in the table opens its post.
- `published: false` is a draft: `pnpm start` shows it, the build leaves it out.
- The home (`/`) is `pages/index/index.md`: a view block without `view:`, the list of `views/lists/index.yaml` (every post, filters, 12 a page), its cards opening `/post/<post id>`; the menu links it with `page: index`. A list view (`views/lists/`) is one way of showing many posts (`as: list`, `table` or `graph`, its columns written out in full); a post view (`views/posts/`) is a post's page: its facts, map, gallery and cover. Every post has one page, `/post/<post id>`. The menu (`site/menu.yaml`) nests: an entry with `items:` is a heading, no link.
- `pages/about-me/index.md` - the About me page (`/page/about-me`), its photo `cover - ….jpg` next to it.
- The Obsidian vault (`~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Míša`) has no copy of the posts, only a fact note per trip, race or piece of gear, with a `Blog:` property and a `## Blog` section linking to the post on the web. A new post gets such a note (or the existing one gets the `Blog` link).

Markdown is not prettier-formatted.

Never use an em dash or en dash anywhere (content, settings, docs, titles): write a plain minus `-` instead.

## No compatibility layers

Never in cowtent-core, the starter or here: when a shape changes (a file, a key, an address, a view), change it everywhere, with no code that still reads the old shape, no conversion, no fallback, no redirect, no shim in tests. Something in an old shape may simply fail; assume the data is in the current shape.

## Views and pages mirror cowtent-core and the starter

For the foreseeable future the views (`views/lists/*.yaml`, `views/posts/*.yaml`) and pages (`pages/*/index.md`) are the same file in three places (except `pages/about-me`, mine only; `site/` is each blog's own, core's `site/index.yaml` the defaults): cowtent-core (`~/vast.ch/cowtent-core`), cowtent-starter (`~/vast.ch/cowtent-starter`) and here. Core must define every one, since a blog without a file falls back to core's; the starter carries a copy for people forking it to look at and change; this blog carries a copy so the defaults are judged on a real blog. To sync, copy every view and page from here into core and the starter, and copy into here whatever only core has; then check they are byte-equal (`cmp`). A change to a view or page is made here and synced in the same piece of work.

## Netlify

Netlify builds on every push to main, so check changes locally first (a production build, `node ~/vast.ch/cowtent-core/bin/cowtent.mjs build`, with its `dist` served locally) and push only to release, everything pending at once.

`netlify.toml` is only the build command and folder. The Content-Security-Policy (a `<meta>` in every page) and the headers (`dist/_headers`: assets cached forever, CORS for swisstopo's GPX) come with cowtent-core's build (its `lib/host.mjs`).
