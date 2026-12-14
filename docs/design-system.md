# Design system

The look blends the product blueprint's editorial direction (calm pages,
ink-blue actions, serif headings on warm paper) with the Pocket Encyclopedia
brand: the orange icon and logo stay, and orange marks kid-facing highlights
and calls to action.

All raw values live in `lib/core/theme/app_tokens.dart`. Feature code reads
colours from `Theme.of(context).colorScheme` and `context.palette`
(`app_palette.dart`), and sizes from `Space`, `Radii` and `Layout`. Do not
write `Color(0x…)` in feature code; add a token instead.

## Colour

| Token | Light | Dark | Use |
|---|---|---|---|
| paper (`surface`) | `#F8F7F3` | `#12171C` | Page background |
| surface (cards) | `#FFFFFF` | `#181E24` | Cards, sheets, navigation |
| ink (`onSurface`) | `#202B36` | `#E6E9EC` | Text |
| inkSoft (`onSurfaceVariant`) | `#5E6A73` | `#A7B1B9` | Metadata (the blueprint's `#6B7780` is 4.3:1 on paper, so it is darkened to 5.2:1) |
| primary | `#315C73` | `#8DBBD3` | Buttons, links, selection |
| gold (`palette.gold`) | `#C59A59` | `#D9B77E` | Section rules and badges only (2.4:1, never text) |
| goldInk (`palette.goldInk`) | `#8A6526` | `#D9B77E` | Category kickers and gold text |
| brand (`palette.brand`) | `#EE6A1A` | `#F5A169` | Logo, highlights |
| brandInk (`tertiary`) | `#B4561C` | `#F5A169` | Orange text and icons (4.6:1) |
| border (`outlineVariant`) | `#E5E6E3` | `#2B343C` | Hairlines; borders come before shadows |
| success / warning / error | `#27845C` / `#B7791F` / `#C74747` | own dark values | Status, always with an icon or words |

Sepia stays as a reading theme with its own palette. Category accent colours
come from the CMS and colour category cards and article art.

## Type

- Headings (display, headline, `titleLarge`): **Source Serif 4** SemiBold.
- Everything else: **Roboto** (bundled, so the web build needs no font CDN).
- Article body: `bodyLarge`, line height 1.6, in a column at most 720 px wide.
- Both fonts cover Vietnamese. Licences: `assets/fonts/licences/`, shown under
  About → Licences.

## Space, shape, motion

- Spacing: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 (`Space`). Phone pages use 20.
- Radius: inputs 12, cards 16, hero 20 (`Radii`).
- Cards: white with a 1 px border, no elevation. Avoid cards inside cards.
- Motion 150–220 ms (`Motion`); `Motion.of` returns zero when the system asks
  for reduced motion.

## Layout

| Width | Navigation | Notes |
|---|---|---|
| < 840 | Bottom bar: Discover, Explore, Search, Saved, Profile | Article opens over the tabs |
| 840–1199 | Icon rail | Content centred |
| ≥ 1200 | Labelled sidebar (256 px) | Content max 1440 |
| ≥ 1100 (article) | | Contents beside the text, current section marked in gold |

`PageBody` and `SliverPageBody` (`core/widgets/responsive.dart`) centre a
column at a maximum width; use `Layout.readingColumn` for text and
`Layout.formColumn` for settings and lists.

## Components

- `SectionHeader`: gold rule, serif title, optional "See all".
- `FeaturedArticleCard`, `ArticleCard`, `ArticleCarousel`, `ArticleArt`,
  `CategoryKicker` (`encyclopedia/presentation/widgets/article_cards.dart`).
- `MessageView` / `AsyncValueView`: empty, error and retry states.
- `SimpleMarkdown`: headings, paragraphs, bullets and bold for the
  editorial pages; no links or HTML.

## Accessibility

- Text contrast at least 4.5:1 (checked for every text token above).
- Touch targets at least 44 × 44.
- Section titles are marked as headings; the side contents marks the
  current entry as selected.
- Status is never shown by colour alone.
