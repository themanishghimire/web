#!/usr/bin/env bash
# Publishes the next guide waiting on the "scheduled" branch once its date arrives.
# Each commit there carries two trailers: Release-On (YYYY-MM-DD) and Guide (folder name in blog/).
set -euo pipefail
today="${TODAY:-$(TZ=Asia/Kathmandu date +%F)}"
for c in $(git rev-list --reverse HEAD..origin/scheduled); do
  on=$(git log -1 --format='%(trailers:key=Release-On,valueonly)' "$c" | tr -d '[:space:]')
  guide=$(git log -1 --format='%(trailers:key=Guide,valueonly)' "$c" | tr -d '[:space:]')
  if [ -z "$on" ] || [ -d "blog/$guide" ]; then continue; fi
  if [[ "$today" < "$on" ]]; then echo "Next: $guide on $on"; exit 0; fi
  git cherry-pick "$c"
  # Add the page to the sitemap and make sure the date shown is the real one.
  python3 - "$guide" "$on" "$today" <<'PY'
import sys, re, datetime
guide, on, today = sys.argv[1:]
site = "https://ghimiremanish.com.np/blog/"
def edit(path, change):
    text = open(path, encoding="utf-8", newline="").read()
    open(path, "w", encoding="utf-8", newline="").write(change(text))
say = lambda d: (lambda x: f"{x.day} {x:%B %Y}")(datetime.date.fromisoformat(d))
edit(f"blog/{guide}/index.html", lambda t: t.replace(on, today).replace(say(on), say(today)))
def sitemap(t):
    t = re.sub("(" + re.escape(f"<loc>{site}</loc>") + r"\s*<lastmod>)[^<]*", lambda m: m[1] + today, t)
    entry = f"  <url>\n    <loc>{site}{guide}/</loc>\n    <lastmod>{today}</lastmod>\n  </url>\n"
    return t if f"{site}{guide}/<" in t else t.replace("</urlset>", entry + "</urlset>")
edit("sitemap.xml", sitemap)
PY
  git commit -qam "Update sitemap for $guide"
  echo "Released: $guide on $today"
  exit 0
done
echo "Nothing left to release"
