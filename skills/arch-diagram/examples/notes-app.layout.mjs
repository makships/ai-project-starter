// Worked example: a small invented notes app. Every name here is made up; a real layout takes its
// facts from the project's own architecture doc.
//
// Render: node ~/.claude/skills/arch-diagram/render.mjs examples/notes-app.layout.mjs --out examples --page examples/notes-app.html

// Two columns inside the app group, with a 40-pixel lane between them for edges.
const A = { x: 300, w: 210 };
const B = { x: 550, w: 210 };
const ROW = [280, 392, 530]; // card tops: row 1, row 2, storage row
const LANE = { mid: 530, right: 780, digest: 815, monitor: 830 };

export default {
  ariaLabel:
    "Architecture of an example notes app. A browser reaches a login gate, then one app service that serves the web app and the API. The API reads and writes the database and keeps attachments in object storage. A scheduler reads the database nightly. Search is built but not live; a weekly email digest is planned. An uptime monitor checks the API and alerts a phone. A strip shows how a note moves from the editor to the database.",
  panels: [
    { x: 20, y: 60, w: 220, h: 150, title: "Users", sub: "sign in with a passkey" },
    { x: 280, y: 60, w: 520, h: 610, title: "Cloud account", sub: "one region, one project" },
    { x: 850, y: 60, w: 300, h: 330, title: "Outside services", sub: "called by the app" },
  ],
  groups: [{ x: 290, y: 236, w: 480, h: 250, label: "One app service" }],
  headings: [{ x: A.x, y: ROW[2] - 12, text: "Storage" }],
  cards: [
    { id: "browser", x: 32, y: 120, w: 196, h: 76, icon: "browser", name: "Browser", lines: ["desktop and phone"] },
    { id: "gate", x: A.x, y: 120, w: A.w, h: 80, icon: "shield", name: "Login gate", lines: ["passkey check on", "every request"] },
    { id: "secrets", x: B.x, y: 120, w: B.w, h: 80, icon: "key", name: "Secrets", lines: ["read at start-up"] },
    { id: "web", x: A.x, y: ROW[0], w: A.w, h: 96, icon: "react", name: "Web app", lines: ["built files, served", "after the gate"], tech: ["react", "vite"] },
    { id: "api", x: B.x, y: ROW[0], w: B.w, h: 96, icon: "code", name: "API", lines: ["routes; every body", "validated"], tech: ["hono", "zod"] },
    { id: "sched", x: A.x, y: ROW[1], w: A.w, h: 80, icon: "clock", name: "Scheduler", lines: ["nightly export,", "weekly cleanup"] },
    { id: "search", x: B.x, y: ROW[1], w: B.w, h: 80, icon: "query", name: "Index", lines: ["full-text search", "over notes"], state: "built" },
    { id: "db", x: A.x, y: ROW[2], w: A.w, h: 96, icon: "db", name: "Database", lines: ["notes, users,", "sharing rules"], tech: ["sqlite"] },
    { id: "files", x: B.x, y: ROW[2], w: B.w, h: 96, icon: "bucket", name: "Object storage", lines: ["attachments,", "nightly exports"] },
    { id: "mail", x: 864, y: 120, w: 272, h: 80, icon: "mail", name: "Email service", lines: ["weekly digest of", "shared notes"], state: "planned" },
    { id: "monitor", x: 864, y: 206, w: 272, h: 80, icon: "pulse", name: "Uptime monitor", lines: ["checks the API", "every minute"] },
    { id: "phone", x: 864, y: 312, w: 272, h: 66, icon: "phone", name: "On-call phone" },
  ],
  edges: [
    { from: "browser", to: "gate", label: "requests", labelAt: [270, 150], labelAnchor: "middle" },
    { from: "gate", to: "web", label: "signed in", labelAt: [413, 224] },
    { from: "web", to: "api" },
    { from: "api", to: "search", dashed: true },
    { from: "sched", to: "db", label: "reads nightly", labelAt: [397, 500], labelAnchor: "end" },
    // API to the database: left into the middle lane, down, then into the top of the card.
    {
      points: (c) => [[c.api.l, c.api.b - 12], [LANE.mid, c.api.b - 12], [LANE.mid, 500], [c.db.cx + 50, 500], [c.db.cx + 50, c.db.t]],
      label: "reads, writes",
      labelAt: [LANE.mid + 4, 438],
      labelAnchor: "middle",
      labelRotate: -90,
    },
    // API to object storage down the right-hand lane.
    {
      points: (c) => [[c.api.r, c.api.cy + 16], [LANE.right, c.api.cy + 16], [LANE.right, c.files.cy], [c.files.r, c.files.cy]],
      label: "attachments",
      labelAt: [LANE.right + 4, 470],
      labelAnchor: "middle",
      labelRotate: -90,
    },
    { points: (c) => [[c.api.r, c.api.t + 16], [LANE.digest, c.api.t + 16], [LANE.digest, c.mail.cy], [c.mail.l, c.mail.cy]], dashed: true },
    { points: (c) => [[c.monitor.l, c.monitor.cy + 14], [LANE.monitor, c.monitor.cy + 14], [LANE.monitor, c.api.t + 40], [c.api.r, c.api.t + 40]] },
    { from: "monitor", to: "phone", label: "alert", labelAt: [1008, 304] },
  ],
  labels: [{ x: LANE.digest - 6, y: 240, text: "digest", anchor: "end" }],
  key: { x: 850, y: 420, w: 300, groupLabel: "one service" },
  pipeline: {
    x: 20,
    y: 700,
    w: 1130,
    title: "From a typed note to a stored row",
    sub: "the same steps for every write",
    steps: [
      { icon: "browser", name: "Editor", lines: ["autosave after", "a pause in typing"] },
      { icon: "shield", name: "1 · Gate", lines: ["passkey session", "checked"] },
      { icon: "code", name: "2 · API", lines: ["body validated,", "owner checked"] },
      { icon: "db", name: "3 · Database", lines: ["one row per", "version"] },
    ],
  },
};

export const page = {
  title: "Notes App Architecture",
  meta: "Worked example for the arch-diagram skill · invented data",
  caption:
    "<strong>Architecture.</strong> A browser signs in at the gate; one service serves the web app and the API, which writes the database and object storage. The strip shows one write end to end.",
  sections: [
    {
      heading: "Stack",
      table: {
        columns: ["Layer", "Choice", "Status", "Note"],
        status: 2,
        rows: [
          ["Web app", "React, Vite", "Live", "Served after the login gate"],
          ["API", "Hono with Zod", "Live", "Every body validated"],
          ["Search", "Full-text index", "Built, not live", "Switched off until load is measured"],
          ["Digests", "Email service", "Planned", "Weekly, shared notes only"],
        ],
      },
    },
    {
      heading: "Rules the design keeps",
      terms: [
        ["One door", "Storage is reached only through the API."],
        ["Versions, not edits", "A save adds a version; nothing is overwritten."],
      ],
    },
  ],
};
