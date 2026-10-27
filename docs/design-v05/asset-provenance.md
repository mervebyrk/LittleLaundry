# v05 garment and stain asset provenance

Checked on 2026-10-27.

## Decision

The five production garment renders remain the existing project-owned files in
`assets/generated/` (`clean_white_shirt.png`, `silk_blouse.png`,
`red_tshirt.png`, `wool_sweater.png`, `blue_jeans.png`). They are the most
visually compatible ready renders: soft, warm-pastel, front-facing, with enough
cloth detail for the cleaning interactions. Their project generation direction
is documented in `docs/asset-prompt-guide.md` and `docs/visual-direction.md`.
They were already in this repository; **no third-party garment file was
acquired or redistributed in v05**.

The stain marks are original procedural SVG overlays in `assets/art/mobile/`,
generated deterministically by `tools/build_mobile_art.py`. They are separate,
transparent layers so the real garment render remains visible and the stain can
fade during the actual GameState cleaning steps.

## External-asset search record

I searched the official/free sources for a ready-made, licensing-clear garment
or stain render that also matched the approved warm pastel mobile-game style:

- Kenney asset catalogue: <https://www.kenney.nl/assets>
- Kenney licensing FAQ: <https://kenney.nl/support>
- OpenGameArt CC0 catalogue: <https://opengameart.org/content/cc0-assets>

Kenney confirms its published asset-page game assets are CC0, including
commercial use and optional attribution. The catalogues reviewed did not yield
a comparable front-facing, non-pixel, warm-pastel garment/stain render that
would improve on the existing production renders. Therefore no download was
made: no purchase, Pinterest image, ambiguous license, or external file is in
this change.

If a later replacement is accepted, record the asset page URL, author, exact
file path, retrieval date, and its included license text here before adding it.
