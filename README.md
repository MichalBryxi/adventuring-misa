# Adventuring Míša

The content of [adventuring-misa.pudr.com](https://adventuring-misa.pudr.com), Michal Bryxí's outdoor blog: trail running, T6 scrambles, Munros, paragliding and gear.

It's a [cowtent](https://github.com/vast-ch/cowtent-core) blog, started from [cowtent-starter](https://github.com/vast-ch/cowtent-starter): only Markdown, photos and settings live here, and cowtent builds them into the site. Netlify builds it on every commit (`netlify.toml`).

```
site/index.yaml                 title, colour, theme
site/menu.yaml                  the menu
site/cover - ….jpg              the sidebar photo, its alt text in its name
site/favicon.svg                the icon
languages/en.yaml               names of the tags, words reworded
posts/<date>-<slug>/index.md    a post at /post/<date>-<slug>
posts/<...>/gallery/            its gallery: "01 - The caption.jpg", its
                                cover "cover - The alt text.jpg"
pages/index/index.md            the home, every adventure at /
pages/races-all/index.md        the races year by year, /page/races-all
pages/races-statistics/index.md the races' graphs, /page/races-statistics
pages/about-me/index.md         the About me page, /page/about-me
views/lists/*.yaml              how the pages list the posts
views/posts/index.yaml          how a post's page shows it
```

```sh
pnpm install
pnpm start    # http://localhost:4200
pnpm build    # dist/, every page prerendered and checked
```

## Licence

The posts, pages, photos and route files are © Michal Bryxí, [CC BY-NC-SA 4.0](LICENSE.md). cowtent itself is MIT.
