// Optional page around an arch-diagram SVG: title, caption, the diagram (scrolls sideways on a
// phone), then any number of sections holding a table or a term list. Light and dark tokens; the
// diagram itself stays on white in both themes, like a printed figure.
//
// buildPage({ title, meta, caption, svg, sections: [
//   { heading, lead?, table?: { columns: [..], rows: [[..]], status?: <column index> }, terms?: [[term, text]] }
// ] })
// A status column renders as a pill: "Live" green, "Planned" grey, anything else amber.
// Text is escaped; caption and lead may hold <strong> only.

const esc = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const rich = (s) => esc(s).replace(/&lt;(\/?)strong&gt;/g, "<$1strong>");
const pill = (s) => `<span class="pill ${s === "Live" ? "live" : s === "Planned" ? "plan" : "built"}">${esc(s)}</span>`;

const DARK = "--bg:#17181a;--ink:#e8eaed;--sub:#9aa0a6;--rule:#3c4043;--live-bg:#0d3a1e;--live:#81c995;--built-bg:#3d2e00;--built:#fdd663;--plan-bg:#2d2f31;--plan:#bdc1c6";

function table({ columns, rows, status }) {
  const cell = (v, i) => (i === status ? `<td>${pill(v)}</td>` : `<td${i > 0 && i === columns.length - 1 ? ' class="note"' : ""}>${esc(v)}</td>`);
  return `<div class="tw"><table><thead><tr>${columns.map((c) => `<th>${esc(c)}</th>`).join("")}</tr></thead><tbody>
${rows.map((r) => `<tr>${r.map(cell).join("")}</tr>`).join("\n")}
</tbody></table></div>`;
}

export function buildPage({ title, meta, caption, svg, sections = [], minWidth = 960 }) {
  if (!title || !svg) throw new Error("buildPage needs a title and the svg");
  const diagram = svg.replace(/^<svg /, '<svg class="arch" ').replace(/ width="\d+" height="\d+"/, ' width="100%"');
  const body = sections
    .map((s) => {
      const parts = [`<h2>${esc(s.heading)}</h2>`];
      if (s.lead) parts.push(`<p class="lead">${rich(s.lead)}</p>`);
      if (s.table) parts.push(table(s.table));
      if (s.terms) parts.push(`<dl>\n${s.terms.map(([t, d]) => `<dt>${esc(t)}</dt><dd>${esc(d)}</dd>`).join("\n")}\n</dl>`);
      return parts.join("\n");
    })
    .join("\n");
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title>
<style>
:root{--bg:#ffffff;--ink:#202124;--sub:#5f6368;--rule:#e3e5e8;--live-bg:#e6f4ea;--live:#137333;--built-bg:#fef7e0;--built:#b06000;--plan-bg:#f1f3f4;--plan:#5f6368}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){${DARK}}}
:root[data-theme="dark"]{${DARK}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:15px/1.55 Roboto,"Helvetica Neue",Helvetica,Arial,sans-serif}
main{max-width:1500px;margin:0 auto;padding:32px 16px 64px}
h1{font-size:28px;font-weight:500;margin:0 0 4px}
.meta{color:var(--sub);margin:0 0 24px}
h2{font-size:19px;font-weight:600;margin:40px 0 12px}
figure{margin:0}
figcaption{margin:0 0 16px;max-width:900px}
.lead{max-width:900px;margin:0 0 12px}
.scroll{overflow-x:auto;border:1px solid var(--rule);border-radius:12px;background:#ffffff;-webkit-overflow-scrolling:touch}
.arch{display:block;min-width:${minWidth}px;height:auto}
.hint{color:var(--sub);font-size:13px;margin:8px 0 0}
.tw{overflow-x:auto}
table{border-collapse:collapse;width:100%;min-width:640px}
th,td{text-align:left;vertical-align:top;padding:9px 12px;border-bottom:1px solid var(--rule)}
th{font-size:12.5px;font-weight:600;color:var(--sub);text-transform:uppercase;letter-spacing:.03em}
td:first-child{font-weight:600;white-space:nowrap}
td.note{color:var(--sub)}
.pill{display:inline-block;font-size:12px;font-weight:600;padding:1px 9px;border-radius:10px;white-space:nowrap}
.live{background:var(--live-bg);color:var(--live)}.built{background:var(--built-bg);color:var(--built)}.plan{background:var(--plan-bg);color:var(--plan)}
dl{display:grid;grid-template-columns:minmax(160px,240px) 1fr;gap:10px 20px;margin:0}
dt{font-weight:600}dd{margin:0;color:var(--sub)}
@media (max-width:640px){table{min-width:0}thead{display:none}tr{display:block;padding:10px 0;border-bottom:1px solid var(--rule)}td{display:block;border:0;padding:2px 0}td:first-child{white-space:normal}dl{grid-template-columns:1fr;gap:2px}dd{margin-bottom:10px}h1{font-size:23px}}
</style></head>
<body><main>
<h1>${esc(title)}</h1>
${meta ? `<p class="meta">${esc(meta)}</p>` : ""}
<figure>
${caption ? `<figcaption>${rich(caption)}</figcaption>` : ""}
<div class="scroll">${diagram}</div>
<p class="hint">On a narrow screen, scroll the diagram sideways.</p>
</figure>
${body}
</main></body></html>
`;
}
