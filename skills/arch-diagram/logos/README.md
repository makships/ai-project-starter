# Logos

Technology logos the engine can place on a card (`icon: "<slug>"`) or in a card's tech row (`tech: ["<slug>"]`). A file is found by slug as `<slug>.svg` or `<slug>.png`. A layout can add its own folder with `logos:` in the layout or `--logos <dir>`; that folder is searched first.

- **Source:** [Simple Icons](https://simpleicons.org), version 16.39.0, licence CC0 (public domain). Each file is the icon's single path with the title removed and a fill set.
- **Trademarks** belong to their owners. The logos are used only to name the technology.
- **Fill:** the brand colour, except Cursor, JSON and Markdown, whose brand colour is black or white and use `#1a1a1a`.

Included: claude, cursor, github, hono, json, markdown, python, react, sqlite, vite, zod.

## Adding one

1. Take the icon from Simple Icons (the `simple-icons` npm package or the website).
2. Strip the `<title>` element.
3. Set the fill on the path.
4. Keep the 24 by 24 viewBox.
5. Save it here as `<slug>.svg` and add the name to the list above.

A technology Simple Icons does not have stays as text or gets a drawn glyph. Never draw an imitation of a brand mark.
