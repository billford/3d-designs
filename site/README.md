# bxbuilds.com

The BX Builds site: a page for every design in `../3D Designs`, built with
[Hugo](https://gohugo.io) and published to GitHub Pages by
`.github/workflows/pages.yml` on every push to `main`.

- `python3 sync_designs.py` makes or refreshes a page per design in
  `content/designs/`. The front matter comes from the design's README; the
  text below the front matter is the design's story and is never touched.
- The intro is `content/_index.md`, the About page `content/about.md`.
- `hugo server` previews it at http://localhost:1313. Empty intros and stories
  show a placeholder there, and nothing on the live site.
