# Assets and provenance

## AI-generated images (OpenRouter)

Generated with the OpenRouter `generate-image` tool, model `recraft/recraft-v4.1`, at a flat USD 0.035 per image.
Three calls were made, the default limit for the challenge's image budget (at most three calls, no retries),
for a total of USD 0.105. No other image was generated.

| File | Ratio | Used for | Prompt (generic visual description) |
|---|---|---|---|
| `docs/assets/openrouter-hero-16x9.webp` | 16:9 | Site hero | "Minimal flat vector illustration of a circular loop: reclaimed timber planks, a steel I-beam and stacked clay bricks arranged around a circle with curved arrows showing reuse; muted sage green, warm grey and terracotta palette; generous empty space on the right third of the frame; no text, no letters, no people, no logos; clean editorial style." |
| `docs/assets/openrouter-brochure-cover-3x4.webp` | 3:4 | Brochure cover | "Abstract editorial illustration of a circular reuse loop made of building materials (wood grain, brick texture, a steel edge) on a warm cream background, soft shadows, minimal, portrait composition with clear space at the top for a title; no text, no logos, no people." |
| `docs/assets/openrouter-material-tiles-1x1.webp` | 1:1 | Material tiles on the site | "Four flat vector material tiles in a 2x2 grid: a reclaimed oak flooring plank, a salvaged clay brick, a structural steel section and a clay roof tile; consistent muted palette, simple icon-like shapes with subtle texture; white background; no text, no labels, no people." |

Notes:

- The prompts contain no business data, no project source, no customer data and no credentials.
- The generated tile set is an illustration, not a literal photograph: the brick is drawn as a hollow block.
  Do not read it as a technical depiction of a product.
- The images contain no text and no logos. Titles and labels are set in HTML or PDF, not in the images.
- AI-generated output may resemble existing works. Review before any commercial use.

## Hand-made vector artwork

Icons and diagrams on the site and in the brochure are hand-written SVG. They are part of this repository.

## Data and fixtures

- `Resources/fixtures/open-meteo-forecast-rotterdam.json`: an Open-Meteo forecast response retrieved on
  2026-12-27 for Rotterdam, used by the parsing tests. Open-Meteo data, used under its free-access terms.
- Synthetic demonstration data is created by `SeedService` in code. It contains no real personal data.
