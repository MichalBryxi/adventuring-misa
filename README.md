# Adventuring Míša

The content of [adventuring-misa.pudr.com](https://adventuring-misa.pudr.com), Michal Bryxí's outdoor blog: trail running, T6 scrambles, Munros, paragliding and gear.

It's a [cowtent](https://github.com/vast-ch/cowtent-core) blog, started from [cowtent-starter](https://github.com/vast-ch/cowtent-starter): only Markdown, photos and settings live here, and cowtent builds them into the site. Netlify builds it on every commit (`netlify.toml`).

```
site/index.yaml                 title, colour, theme
site/facts.yaml                 the facts of the front matter, cowtent's and this blog's
site/files.yaml                 a post's files on the map, in the gallery, as the cover
site/cover - ….jpg              the sidebar photo, its alt text in its name
site/favicon.svg                the icon
languages/en.yaml               names of the tags, words reworded
posts/01 - Adventures/          the home, /, a post each: <date>-<slug>/index.md
posts/02 - Races/               the races: Year by year, Stats, Map
posts/03 - Reviews/             the gear reviews
posts/04 - About me/index.md    the About me page, /about-me
posts/<folder>/view.yaml        how a folder's posts show, over cowtent's default view
posts/<folder>/<post>/gallery/  its gallery: "01 - The caption.avif", its
                                cover "cover - The alt text.avif"
posts/<folder>/<post>/routes/   its routes on the map: route.gpx
```

```sh
pnpm install
pnpm start    # http://localhost:4200
pnpm build    # dist/, every page prerendered and checked
```

## Licence

The posts, pages, photos and route files are © Michal Bryxí, [CC BY-NC-SA 4.0](LICENSE.md). cowtent itself is MIT.
