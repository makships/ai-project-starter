---
name: arch-diagram
description: Draw or update an architecture diagram (system overview, components, data flow, "how the pieces fit") as a card-and-panel SVG and 2x PNG, with labelled arrows, a key, and an optional page. Use when asked for an architecture, system or components diagram, or a process flow, or to update one made with this skill.
---

# Architecture diagrams

A generic engine (`render.mjs`) plus one layout file per diagram. The layout holds every fact and every coordinate; the engine holds none. The engine refuses to write a diagram whose text runs out of its card, whose cards overlap, whose labels collide, or which names a clock time. It needs Node 18 or newer, and Google Chrome for the PNG (use `--no-png` without it).

Files in this skill:

- `render.mjs`: the engine and command line.
- `page.mjs`: optional page wrapper (title, the diagram, then tables).
- `logos/`: technology logos and their licences (`logos/README.md`).
- `examples/notes-app.layout.mjs`: a worked example with invented data, and its rendered `.svg`, `.png` and `.html`.

## Workflow

1. **Facts first.** Read the project's docs, config and code before placing a card. Every card and label must trace to something real. A diagram drawn from memory is wrong.
2. **List the parts** before any coordinates: panels (who owns or hosts it), cards (one per real part), arrows (what flows, which way), and each part's state.
3. **Copy the example** into your project, for example `docs/design/<name>/<name>.layout.mjs`, and edit it. Place cards on a grid: pick column x and width constants and row tops, and leave 20 to 40 pixel lanes between columns for arrows.
4. **Render:** `node ~/.claude/skills/arch-diagram/render.mjs <layout.mjs> --out docs [--name <base>] [--page <out.html>]`. Fix every reported problem by moving or resizing, never by turning a check off.
5. **Look at the PNG.** The checks are approximate: they miss a label on a dashed border, a missing arrowhead, an avoidable crossing, a crowded corner. Re-render until it reads cleanly at a glance.
6. **Commit** the layout, the SVG and the PNG together. If you also want a test that the SVG matches its layout, `--check` exits 1 when a fresh render differs from the committed SVG.

## Style rules

- **One card per real part.** One card per database, bucket, service or job. Never one "Integrations" card standing for four things; never two cards for one thing.
- **Flow reads left to right**, wrapping top to bottom like text. A leftward or upward arrow is allowed only for a read, a return flow, or a link to a planned part, and is drawn `dashed: true` (or `back: true` for a solid line). Say in the key what a dashed arrow means (`key.flowLabel`).
- **Every arrow labelled or obvious.** Label it with what moves ("reads nightly", "raw, encrypted first") unless the two card names already say it. Arrows point the way the data or request goes.
- **Three states, only three:** `live` (solid card), `built` (solid, amber "built, not live" tag), `planned` (dashed card, grey "planned" tag). Show the key whenever more than one state appears.
- **Frequencies, not clock times.** Write "daily", "weekly", "every 5 minutes". An exact time goes stale the day it changes, so the engine fails on `HH:MM`, `UTC` and `5 am`.
- **No private names.** No real service, bucket, repository, account, company or person names. Say "the web service", "raw store", "private repository". Keep a list of your private names in a file you never commit and pass `--forbid <file>` (one name per line); the render fails on any whole-word match.
- **Panels are ownership or hosting** (your cloud account, outside services, your laptop, GitHub). A dashed **group** is one deployable unit inside a panel. Column headings (small capitals) name a column of like cards.
- **Grey detail lines say what the part does or holds, in plain English**, two or three short lines. Product names go in the card name or the tech row.
- **Logos only from `logos/`.** A technology with no logo gets a drawn glyph, or text only. Never draw an imitation of a brand mark.
- **Pipeline strip** for the one path that matters most end to end (request to stored row). Numbered steps, in the order the code runs.
- **The aria label is required:** one paragraph saying what the picture shows, for screen readers.

## Layout file format

A JS module whose default export is an object (or a function returning one). Coordinates are pixels; the canvas sizes itself to the content plus a 20-pixel margin unless `width` and `height` are given.

```js
export default {
  ariaLabel: "One paragraph describing the diagram.",      // required
  logos: "./logos",                                         // optional project folder, searched first
  panels:   [{ x, y, w, h, title, sub }],
  groups:   [{ x, y, w, h, label }],                        // dashed outline: one deployable unit
  headings: [{ x, y, text }],                               // small capitals over a column
  cards:    [{ id, x, y, w, h, icon, name, lines: [], tech: [], state: "live" | "built" | "planned", tag, tagPos: "top" | "bottom" }],
  edges: [
    { from: "browser", to: "gate", label: "requests" },      // auto: straight in one band, else one elbow
    { from: "a", to: "b", x: 412 },                          // pin the straight line's x (or y)
    { from: "render", to: "folder", back: true },             // a return flow drawn solid
    { points: (c) => [[c.api.r, c.api.cy], [780, c.api.cy], [780, c.db.cy], [c.db.r, c.db.cy]],
      label: "writes", labelAt: [784, 470], labelAnchor: "middle", labelRotate: -90, dashed: true, head: true },
  ],
  labels:   [{ x, y, text, anchor: "start" | "middle" | "end", rotate: 0 }],
  key:      { x, y, w, groupLabel: "inside one service", icons: { live, planned, built } },
  pipeline: { x, y, w, title, sub, steps: [{ icon, name, lines }] },
  extra(d, boxes) {},                                       // escape hatch: draw with d.card, d.line, d.label
};
export const page = { title, meta, caption, sections: [{ heading, lead, table: { columns, rows, status }, terms }] };
```

A card box (`c.<id>` in a points function) has `l r t b cx cy w h`. A card needs `h >= 56 + 18 * (lines - 1)`; use 76 for one line, 80 for two, 98 for three, 116 for four. The tech row sits in the bottom-right corner, so keep the last line short or the card taller.

Icons: a drawn glyph (browser, bank, chart, feed, list, upload, shield, clock, plug, query, coins, pie, candles, db, bucket, key, logs, pulse, bell, phone, laptop, model, service, user, server, cloud, queue, lock, globe, mail, code) or a logo name from `logos/`. An unknown name fails the render and lists the folders searched.

## What the render checks (and fails on)

| Check | Means |
| --- | --- |
| text too wide | a name, detail line, panel title or group label is wider than its box |
| lines run past the bottom | the card is too short for its lines |
| cards overlap | two cards share pixels (key and pipeline cards are exempt) |
| label collision | a free label, heading or group label overlaps another one or a card |
| clock times | `HH:MM`, `UTC` or `5 am` in any text |
| private names | a term from `--forbid <file>` appears as a whole word in any text |
| backwards arrow | an arrow ends left of its start in the same row, or runs straight up, and is neither `dashed` nor `back: true` |

## Process flows

The same engine draws a process flow. Make each step a card, join them with labelled arrows, and put the main path in the pipeline strip. Use panels for who does each step.
