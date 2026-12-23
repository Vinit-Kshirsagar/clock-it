# Clock It

Clock It is a native macOS app and desktop widget. It reads your current wallpaper, designs analog and digital clocks that belong on that image, and lets you iterate on the art style.

## Features

- Reads the current Mac wallpaper automatically
- Generates four distinct clock designs from that wallpaper
- Analog and digital faces with different geometry, materials, and type
- Style iteration from a short prompt, such as `quieter` or `art deco`
- Native macOS WidgetKit desktop widget
- Local fallback styles when no API key is available

## Requirements

- macOS 14 or later
- Xcode 15 or later
- An optional SpaceXSI API key for AI style generation

## Quick start

1. Clone the repository.
2. Open `ClockIt.xcodeproj` in Xcode.
3. Select the **ClockIt** target, open **Signing & Capabilities**, and choose your team.
4. Run the **ClockIt** scheme.
5. Paste your API key in Clock It Settings if you want AI-generated styles.
6. Control-click the wallpaper, choose **Edit Widgets**, and add **Clock It**.

More detail is in [docs/SETUP.md](docs/SETUP.md).

## Project layout

```text
ClockIt/            macOS studio app
ClockItWidget/      native WidgetKit extension
Shared/             style schema, storage, and clock renderers
docs/               setup, architecture, and widget notes
ClockIt.xcodeproj   Xcode project
```

## Documentation

- [Setup](docs/SETUP.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Desktop widget](docs/WIDGET.md)

## API key

Style generation uses SpaceXSI (`grok-4.7`). Store the key in Clock It Settings or export `XAI_API_KEY` before launching the app. The key is never committed to this repository.

If no key is available, Clock It falls back to colors sampled from the wallpaper and a curated set of clock styles.
