import AppKit
import Foundation

enum StyleDirector {
    static func generate(wallpaper: NSImage?, family: ClockFamily?) async -> StyleBatch {
        let fallback = FallbackStyles.batch(from: wallpaper)
        guard let key = APIKeyStore.load() else { return fallback }
        let jpeg = wallpaper.flatMap { WallpaperCapture.jpegData(from: $0) }
        let familyLine = family.map { "Lock every style to \($0.rawValue)." } ?? "Return two analog and two digital styles."
        let user = """
        Read this Mac wallpaper and invent four clock widget designs that feel native to it.
        \(familyLine)
        Each style must change geometry, not just color. Use the allowed tokens exactly.
        Keep time readable. Prefer contrast against the wallpaper.
        """
        do {
            let data = try await GrokClient(apiKey: key).completeJSON(
                system: systemPrompt,
                userText: user,
                imageJPEG: jpeg,
                schemaName: "clock_style_batch",
                schema: batchSchema
            )
            var batch = try JSONDecoder.clockIt.decode(StyleBatch.self, from: data)
            batch.styles = Array(batch.styles.prefix(4)).map(sanitize)
            if batch.styles.isEmpty { return fallback }
            return batch
        } catch {
            NSLog("Clock It generation failed: \(error.localizedDescription)")
            return fallback
        }
    }

    static func iterate(current: ClockStyle, wallpaper: NSImage?, reading: WallpaperReading?, prompt: String, family: ClockFamily?) async -> ClockStyle {
        let fallback = FallbackStyles.iterate(current, prompt: prompt, family: family)
        guard let key = APIKeyStore.load() else { return fallback }
        let jpeg = wallpaper.flatMap { WallpaperCapture.jpegData(from: $0) }
        let familyLine = family.map { "Keep the clock \($0.rawValue)." } ?? "You may keep or change analog/digital if the user asks."
        let user = """
        Current style JSON:
        \(encode(current))
        Wallpaper reading: \(reading?.title ?? "") / \(reading?.mood ?? "") / \(reading?.motifs ?? "")
        User iteration request: \(prompt)
        \(familyLine)
        Return one new ClockStyle that stays inspired by the wallpaper and honors the request.
        Change the art direction enough that it feels like a new design.
        """
        do {
            let data = try await GrokClient(apiKey: key).completeJSON(
                system: systemPrompt,
                userText: user,
                imageJPEG: jpeg,
                schemaName: "clock_style",
                schema: styleSchema
            )
            return sanitize(try JSONDecoder.clockIt.decode(ClockStyle.self, from: data))
        } catch {
            NSLog("Clock It iteration failed: \(error.localizedDescription)")
            return fallback
        }
    }

    private static let systemPrompt = """
    You are Clock It's art director. Design live clock widgets inspired by a wallpaper.
    Never invent a static clock image. Return structured style tokens only.
    Allowed analog.faceShape: circle, squircle, hex, arch, portal.
    Allowed analog.tickStyle: lines, dots, roman, constellation, stained, none.
    Allowed analog.handStyle: baton, sword, railway, neon, leaf, needle.
    Allowed analog.numeralStyle: none, arabic, roman, orbit.
    Allowed digital.glyphStyle: editorial, splitFlap, neon, lcd, brutalist, liquid, poster.
    Allowed digital.layout: inline, stacked, poster, corner.
    Allowed materials.surface: glass, paper, metal, enamel, fog, grain.
    Allowed materials.finish: matte, gloss, glow.
    Allowed ornament.motif: none, stars, waves, grid, foliage, rays, halftone.
    Allowed typeface: sans, serif, mono, rounded, display.
    Colors must be #RRGGBB. ornament.density is 0 to 1.
    Make the four styles feel like different objects, not recolors.
    """

    private static func sanitize(_ style: ClockStyle) -> ClockStyle {
        var next = style
        if next.id.isEmpty { next.id = UUID().uuidString }
        if !ClockStyleCatalog.analogShapes.contains(next.analog.faceShape) { next.analog.faceShape = "circle" }
        if !ClockStyleCatalog.tickStyles.contains(next.analog.tickStyle) { next.analog.tickStyle = "lines" }
        if !ClockStyleCatalog.handStyles.contains(next.analog.handStyle) { next.analog.handStyle = "baton" }
        if !ClockStyleCatalog.numeralStyles.contains(next.analog.numeralStyle) { next.analog.numeralStyle = "arabic" }
        if !ClockStyleCatalog.glyphStyles.contains(next.digital.glyphStyle) { next.digital.glyphStyle = "editorial" }
        if !ClockStyleCatalog.digitalLayouts.contains(next.digital.layout) { next.digital.layout = "inline" }
        if !ClockStyleCatalog.surfaces.contains(next.materials.surface) { next.materials.surface = "glass" }
        if !ClockStyleCatalog.finishes.contains(next.materials.finish) { next.materials.finish = "matte" }
        if !ClockStyleCatalog.motifs.contains(next.ornament.motif) { next.ornament.motif = "none" }
        if !ClockStyleCatalog.typefaces.contains(next.typeface) { next.typeface = "sans" }
        next.ornament.density = min(max(next.ornament.density, 0), 1)
        return next
    }

    private static func encode(_ style: ClockStyle) -> String {
        (try? String(data: JSONEncoder.clockIt.encode(style), encoding: .utf8)) ?? "{}"
    }

    private static var batchSchema: [String: Any] {
        [
            "type": "object",
            "additionalProperties": false,
            "required": ["reading", "styles"],
            "properties": [
                "reading": readingSchema,
                "styles": [
                    "type": "array",
                    "minItems": 4,
                    "maxItems": 4,
                    "items": styleSchema
                ]
            ]
        ]
    }

    private static var readingSchema: [String: Any] {
        [
            "type": "object",
            "additionalProperties": false,
            "required": ["title", "mood", "paletteNotes", "motifs"],
            "properties": [
                "title": ["type": "string"],
                "mood": ["type": "string"],
                "paletteNotes": ["type": "string"],
                "motifs": ["type": "string"]
            ]
        ]
    }

    private static var styleSchema: [String: Any] {
        [
            "type": "object",
            "additionalProperties": false,
            "required": ["id", "name", "family", "artStyle", "mood", "caption", "palette", "typeface", "analog", "digital", "materials", "ornament"],
            "properties": [
                "id": ["type": "string"],
                "name": ["type": "string"],
                "family": ["type": "string", "enum": ["analog", "digital"]],
                "artStyle": ["type": "string"],
                "mood": ["type": "string"],
                "caption": ["type": "string"],
                "typeface": ["type": "string"],
                "palette": [
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["background", "face", "ink", "accent", "glow", "muted"],
                    "properties": [
                        "background": ["type": "string"],
                        "face": ["type": "string"],
                        "ink": ["type": "string"],
                        "accent": ["type": "string"],
                        "glow": ["type": "string"],
                        "muted": ["type": "string"]
                    ]
                ],
                "analog": [
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["faceShape", "tickStyle", "handStyle", "numeralStyle", "showSeconds"],
                    "properties": [
                        "faceShape": ["type": "string"],
                        "tickStyle": ["type": "string"],
                        "handStyle": ["type": "string"],
                        "numeralStyle": ["type": "string"],
                        "showSeconds": ["type": "boolean"]
                    ]
                ],
                "digital": [
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["glyphStyle", "layout", "showSeconds", "showDate"],
                    "properties": [
                        "glyphStyle": ["type": "string"],
                        "layout": ["type": "string"],
                        "showSeconds": ["type": "boolean"],
                        "showDate": ["type": "boolean"]
                    ]
                ],
                "materials": [
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["surface", "finish"],
                    "properties": [
                        "surface": ["type": "string"],
                        "finish": ["type": "string"]
                    ]
                ],
                "ornament": [
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["motif", "density"],
                    "properties": [
                        "motif": ["type": "string"],
                        "density": ["type": "number"]
                    ]
                ]
            ]
        ]
    }
}
