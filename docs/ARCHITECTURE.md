# Architecture

Clock It has three parts: a studio app, a shared rendering layer, and a native macOS widget.

```text
Wallpaper
   │
   ▼
ClockIt studio ──► Grok style generation
   │
   ▼
Shared ClockStyle + renderers
   │
   ▼
WidgetKit desktop widget
```

## Studio app

`ClockIt/` owns the user-facing workflow.

- `Wallpaper/WallpaperCapture.swift` reads the current desktop image.
- `Studio/` shows the wallpaper, live clock preview, gallery, and iteration field.
- `AI/` sends the wallpaper to SpaceXSI and turns the response into `ClockStyle` values.

The live clock is drawn in the studio. The model returns style tokens, not a static clock image, so the time stays correct.

## Shared layer

`Shared/` is compiled into both the app and the widget.

- `ClockStyle.swift` is the style schema: family, palette, analog tokens, digital tokens, materials, and ornament.
- `Render/` draws analog and digital faces with SwiftUI.
- `ClockStore.swift` saves the selected style for the widget through the app group `group.com.vinitk.clockit`.
- `FallbackStyles.swift` builds local styles from wallpaper colors when AI is unavailable.

## Widget

`ClockItWidget/` is a WidgetKit extension. It loads the saved style and renders the same faces used in the studio. Timeline entries advance once per minute.

## Style generation

1. The studio captures and downscales the wallpaper.
2. Grok reads the image and returns a wallpaper reading plus four `ClockStyle` objects.
3. The user can lock analog or digital and ask for another art direction.
4. The selected style is written to the app group and the widget timelines reload.
