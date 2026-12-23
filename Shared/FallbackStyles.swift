import AppKit
import Foundation

enum FallbackStyles {
    static func batch(from image: NSImage?) -> StyleBatch {
        let colors = dominantHexes(from: image)
        let reading = WallpaperReading(
            title: "From your wallpaper",
            mood: "Local palette styles. Add an API key in Settings for AI art directions.",
            paletteNotes: [colors.background, colors.face, colors.accent, colors.glow, colors.muted].joined(separator: ", "),
            motifs: "color, light, and contrast"
        )
        return StyleBatch(reading: reading, styles: styles(palette: colors))
    }

    static func defaultStyles() -> [ClockStyle] {
        styles(palette: dominantHexes(from: nil))
    }

    static func styles(palette colors: PaletteSwatches) -> [ClockStyle] {
        let bg = colors.background
        let face = colors.face
        let ink = contrastingInk(for: bg)
        let accent = colors.accent
        let glow = colors.glow
        let muted = colors.muted

        return [
            make(
                id: "fallback-railway",
                name: "Night Railway",
                family: .analog,
                artStyle: "Swiss railway instrument",
                mood: "precise dusk",
                caption: "A quiet observatory face pulled from the wallpaper dusk.",
                palette: .init(background: bg, face: face, ink: ink, accent: accent, glow: glow, muted: muted),
                typeface: "sans",
                analog: .init(faceShape: "circle", tickStyle: "lines", handStyle: "railway", numeralStyle: "none", showSeconds: true),
                digital: .init(glyphStyle: "editorial", layout: "inline", showSeconds: false, showDate: true),
                materials: .init(surface: "enamel", finish: "matte"),
                ornament: .init(motif: "rays", density: 0.35)
            ),
            make(
                id: "fallback-orbit",
                name: "Orbital Glass",
                family: .analog,
                artStyle: "celestial instrument",
                mood: "wide night",
                caption: "Hour marks become a small constellation around the glass.",
                palette: .init(background: bg, face: face, ink: ink, accent: glow, glow: accent, muted: muted),
                typeface: "rounded",
                analog: .init(faceShape: "portal", tickStyle: "constellation", handStyle: "needle", numeralStyle: "orbit", showSeconds: true),
                digital: .init(glyphStyle: "liquid", layout: "stacked", showSeconds: true, showDate: true),
                materials: .init(surface: "glass", finish: "glow"),
                ornament: .init(motif: "stars", density: 0.7)
            ),
            make(
                id: "fallback-editorial",
                name: "Wallpaper Editorial",
                family: .digital,
                artStyle: "magazine masthead",
                mood: "printed light",
                caption: "The hour sits like a cover line over the wallpaper.",
                palette: .init(background: bg, face: face, ink: ink, accent: accent, glow: glow, muted: muted),
                typeface: "serif",
                analog: .init(faceShape: "arch", tickStyle: "dots", handStyle: "leaf", numeralStyle: "roman", showSeconds: false),
                digital: .init(glyphStyle: "editorial", layout: "poster", showSeconds: false, showDate: true),
                materials: .init(surface: "paper", finish: "matte"),
                ornament: .init(motif: "halftone", density: 0.4)
            ),
            make(
                id: "fallback-neon",
                name: "Afterimage Neon",
                family: .digital,
                artStyle: "night signage",
                mood: "electric rain",
                caption: "Tube light numerals borrowed from the brightest wallpaper edge.",
                palette: .init(background: "#07080C", face: face, ink: "#F7F1E8", accent: accent, glow: glow, muted: muted),
                typeface: "rounded",
                analog: .init(faceShape: "hex", tickStyle: "stained", handStyle: "neon", numeralStyle: "arabic", showSeconds: true),
                digital: .init(glyphStyle: "neon", layout: "stacked", showSeconds: true, showDate: true),
                materials: .init(surface: "glass", finish: "glow"),
                ornament: .init(motif: "grid", density: 0.45)
            )
        ]
    }

    static func iterate(_ style: ClockStyle, prompt: String, family: ClockFamily?) -> ClockStyle {
        var next = style
        next.id = UUID().uuidString
        next.family = family ?? style.family
        let lower = prompt.lowercased()
        if lower.contains("analog") { next.family = .analog }
        if lower.contains("digital") { next.family = .digital }
        if lower.contains("neon") {
            next.digital.glyphStyle = "neon"
            next.analog.handStyle = "neon"
            next.materials.finish = "glow"
            next.name = "Neon Iteration"
        } else if lower.contains("paper") || lower.contains("editorial") {
            next.digital.glyphStyle = "editorial"
            next.materials.surface = "paper"
            next.typeface = "serif"
            next.name = "Paper Iteration"
        } else if lower.contains("brutal") {
            next.digital.glyphStyle = "brutalist"
            next.digital.layout = "stacked"
            next.typeface = "sans"
            next.name = "Brutalist Iteration"
        } else if lower.contains("quiet") || lower.contains("minimal") {
            next.analog.numeralStyle = "none"
            next.analog.tickStyle = "dots"
            next.ornament.density = 0.15
            next.name = "Quiet Iteration"
        } else {
            next.analog.faceShape = ClockStyleCatalog.analogShapes.randomElement() ?? next.analog.faceShape
            next.digital.glyphStyle = ClockStyleCatalog.glyphStyles.randomElement() ?? next.digital.glyphStyle
            next.ornament.motif = ClockStyleCatalog.motifs.randomElement() ?? next.ornament.motif
            next.name = "\(style.name) II"
        }
        next.caption = prompt.isEmpty ? next.caption : "Iteration: \(prompt)"
        next.artStyle = prompt.isEmpty ? next.artStyle : prompt
        return next
    }

    private static func make(
        id: String,
        name: String,
        family: ClockFamily,
        artStyle: String,
        mood: String,
        caption: String,
        palette: ClockPalette,
        typeface: String,
        analog: AnalogTokens,
        digital: DigitalTokens,
        materials: ClockMaterials,
        ornament: ClockOrnament
    ) -> ClockStyle {
        ClockStyle(
            id: id,
            name: name,
            family: family,
            artStyle: artStyle,
            mood: mood,
            caption: caption,
            palette: palette,
            typeface: typeface,
            analog: analog,
            digital: digital,
            materials: materials,
            ornament: ornament
        )
    }

    struct PaletteSwatches {
        var background: String
        var face: String
        var accent: String
        var glow: String
        var muted: String
    }

    private static func dominantHexes(from image: NSImage?) -> PaletteSwatches {
        let fallback = PaletteSwatches(background: "#10141C", face: "#1C2433", accent: "#E8B86D", glow: "#F4E1C1", muted: "#8A93A6")
        guard let image, let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff) else {
            return fallback
        }
        let width = bitmap.pixelsWide
        let height = bitmap.pixelsHigh
        var samples: [(hex: String, count: Int, luma: Double, sat: Double)] = []
        var buckets: [String: (count: Int, luma: Double, sat: Double)] = [:]
        let stepX = max(width / 28, 1)
        let stepY = max(height / 28, 1)
        for x in stride(from: 0, to: width, by: stepX) {
            for y in stride(from: 0, to: height, by: stepY) {
                guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                let r = Double(color.redComponent)
                let g = Double(color.greenComponent)
                let b = Double(color.blueComponent)
                let maxC = max(r, g, b)
                let minC = min(r, g, b)
                let sat = maxC == 0 ? 0 : (maxC - minC) / maxC
                let luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
                let qr = min(255, Int((r * 255 / 16).rounded()) * 16)
                let qg = min(255, Int((g * 255 / 16).rounded()) * 16)
                let qb = min(255, Int((b * 255 / 16).rounded()) * 16)
                let key = String(format: "#%02X%02X%02X", qr, qg, qb)
                let current = buckets[key] ?? (0, luma, sat)
                buckets[key] = (current.count + 1, luma, sat)
            }
        }
        samples = buckets.map { ($0.key, $0.value.count, $0.value.luma, $0.value.sat) }
        let byCount = samples.sorted { $0.count > $1.count }
        let background = byCount.first?.hex ?? fallback.background
        let face = byCount.dropFirst().first?.hex ?? fallback.face
        let accent = samples.filter { $0.sat > 0.28 && $0.luma > 0.18 }.sorted { ($0.sat * 1.4 + $0.luma) > ($1.sat * 1.4 + $1.luma) }.first?.hex
            ?? samples.sorted { $0.luma > $1.luma }.first?.hex
            ?? fallback.accent
        let glow = samples.sorted { $0.luma > $1.luma }.first?.hex ?? fallback.glow
        let muted = byCount.dropFirst(2).first?.hex ?? fallback.muted
        return PaletteSwatches(background: background, face: face, accent: accent, glow: glow, muted: muted)
    }

    private static func contrastingInk(for hex: String) -> String {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value & 0xFF0000) >> 16)
        let g = Double((value & 0x00FF00) >> 8)
        let b = Double(value & 0x0000FF)
        let luminance = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
        return luminance > 0.62 ? "#141414" : "#F7F1E8"
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
