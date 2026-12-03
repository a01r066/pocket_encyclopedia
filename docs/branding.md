# Branding

The app icon is **Encyclopedia & Lens**: a lettered encyclopedia set with a
magnifying glass revealing the world, on a warm orange gradient. All artwork
is original. The wordmark is outlined from [Nunito](https://fonts.google.com/specimen/Nunito)
(SIL Open Font License), so no font needs to be installed to render it.

## Colours

| Role | Hex |
|---|---|
| Icon gradient (top → bottom) | `#FFB847` → `#EE6A1A` |
| Splash / launch background | `#F58E2F` |
| Wordmark & outlines (navy) | `#12305A` / `#10284A` |
| Volume spines | `#C8423A` `#1E8C8C` `#4A4FC4` `#3E9E57` |
| Gold accents | `#FFD66B` |

## Sources → outputs

Edit the SVGs in `assets/branding/source/`, then regenerate everything:

```bash
brew install librsvg && pip3 install pillow   # once
python3 tool/branding/generate_icons.py
```

| Source | Used for |
|---|---|
| `app_icon.svg` | iOS `AppIcon` + `AppIcon-prod` (1024 px, single-size set), App Store icon |
| `app_icon_dev.svg` | iOS `AppIcon-dev` (DEV badge) |
| `app_icon_notext.svg` | Android legacy launcher icon (prod), Play Store 512 px icon |
| `app_icon_notext_dev.svg` | Android legacy launcher icon (dev) |
| `android_background.svg` | Android adaptive icon background layer |
| `android_foreground.svg` | Android adaptive foreground (prod), Android 12+ splash icon |
| `android_foreground_dev.svg` | Android adaptive foreground (dev, DEV badge) |
| `launch_logo.svg` | iOS launch screen, Android launch screen before Android 12 |
| `logo_mark.svg` | In-app logo (`AppLogo` widget): Explore header, sign-in page |

Notes:
- **iOS** uses the version with the "Pocket" wordmark; **Android** uses the
  one without, because launcher masks (circle, squircle) would clip the text.
- iOS icon PNGs are saved without an alpha channel (App Store requirement).
- Android adaptive art sits inside the 66 dp safe circle, so no launcher mask
  cuts it. Dev overrides only the foreground and legacy icon (`src/dev/res`).
- iOS caches launch screens: delete the app from the simulator/device to see
  a changed launch screen.
- Store-ready icons: `assets/branding/store/` (not bundled in the app).
