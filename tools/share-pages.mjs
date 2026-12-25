// Makes p/NUMBER.html for every part, so a shared link shows that part's photo and name.
// Run after adding or renaming a part:  node tools/share-pages.mjs
import { readFileSync, writeFileSync } from "node:fs";
const s = readFileSync("index.html", "utf8"), a = s.indexOf("const PARTS = [") + 14;
const PARTS = eval(s.slice(a, s.indexOf("\n];", a) + 2));
const b = s.indexOf("const INFO = {") + 13, INFO = eval("(" + s.slice(b, s.indexOf("\n};", b) + 2) + ")");
const esc = t => t.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");
const site = "https://boosthaus.me";
for (const [no, eng, name, , fits] of PARTS) {
  const title = esc((eng === "Hoses and filters" ? "" : eng + " ") + name) + " · BOOSTHAUS";
  const desc = esc((INFO[no] || [fits[0].replace(/^\?/, "")])[0]);
  const img = `${site}/img/${String(no).padStart(2, "0")}.jpg`, to = `/?part=${no}`;
  writeFileSync(`p/${no}.html`, `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title}</title><meta name="description" content="${desc}"><link rel="canonical" href="${site}/">
<meta property="og:type" content="website"><meta property="og:site_name" content="BOOSTHAUS"><meta property="og:url" content="${site}/p/${no}">
<meta property="og:title" content="${title}"><meta property="og:description" content="${desc}">
<meta property="og:image" content="${img}"><meta property="og:image:width" content="960"><meta property="og:image:height" content="720"><meta name="twitter:card" content="summary_large_image">
<style>body{background:#000;color:#fff;font:16px system-ui;padding:24px}a{color:#5C93FF}</style>
<script>location.replace("${to}")</script><noscript><meta http-equiv="refresh" content="0;url=${to}"></noscript>
</head><body><a href="${to}">${title}</a></body></html>
`);
}
console.log(PARTS.length + " pages");
