# BOOSTHAUS website

Public parts shop for BOOSTHAUS by Thebian Performance. Plain HTML, no build step.

- Hosting: Cloudflare Pages, build command empty, output directory `/`.
- Settings (WhatsApp number, app link) are at the top of the script in `index.html`.
- Parts, prices and fitment are in the `PARTS` list in `index.html`. Live selling prices come from the Thebian app.
- `supabase/16-website-stock.sql` is run once in Supabase (SQL Editor). It is not used by the site itself.
- `p/` holds one small page per part, so shared links show that part's photo. After adding or renaming a part, run `node tools/share-pages.mjs`.
- Packages (name, parts, price) also come live from the app through `supabase/18-website-packages.sql`. `PACKAGES_BASE` in `index.html` is the fallback and holds the "fits" line per engine.
- Launch prices: `LAUNCH` and `LAUNCH_END` in `index.html`. The app keeps the normal prices; the site returns to them by itself on 1 March 2027.

## Parts follow the app

`supabase/22-website-parts.sql` adds `boosthaus_parts()`. With it, a part added in the app shows on the site by itself (app name, engine, photo, price), a hidden part disappears, and discounts set in the app replace the `LAUNCH` list. For a new part, the description, exact fitment and share-preview picture are still written here: add it to `PARTS`, `CODES`, `INFO`, add its photos, and run the share-pages tool.
