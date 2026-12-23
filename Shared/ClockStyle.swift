import Foundation

enum ClockFamily: String, Codable, CaseIterable, Identifiable, Hashable {
    case analog
    case digital

    var id: String { rawValue }

    var title: String {
        switch self {
        case .analog: return "Analog"
        case .digital: return "Digital"
        }
    }
}

struct ClockPalette: Codable, Hashable {
    var background: String
    var face: String
    var ink: String
    var accent: String
    var glow: String
    var muted: String
}

struct AnalogTokens: Codable, Hashable {
    var faceShape: String
    var tickStyle: String
    var handStyle: String
    var numeralStyle: String
    var showSeconds: Bool
}

struct DigitalTokens: Codable, Hashable {
    var glyphStyle: String
    var layout: String
    var showSeconds: Bool
    var showDate: Bool
}

struct ClockMaterials: Codable, Hashable {
    var surface: String
    var finish: String
}

struct ClockOrnament: Codable, Hashable {
    var motif: String
    var density: Double
}

struct ClockStyle: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var family: ClockFamily
    var artStyle: String
    var mood: String
    var caption: String
    var palette: ClockPalette
    var typeface: String
    var analog: AnalogTokens
    var digital: DigitalTokens
    var materials: ClockMaterials
    var ornament: ClockOrnament

    func withFamily(_ family: ClockFamily) -> ClockStyle {
        var copy = self
        copy.family = family
        return copy
    }
}

struct WallpaperReading: Codable, Hashable {
    var title: String
    var mood: String
    var paletteNotes: String
    var motifs: String
}

struct StyleBatch: Codable, Hashable {
    var reading: WallpaperReading
    var styles: [ClockStyle]
}

enum ClockStyleCatalog {
    static let analogShapes = ["circle", "squircle", "hex", "arch", "portal"]
    static let tickStyles = ["lines", "dots", "roman", "constellation", "stained", "none"]
    static let handStyles = ["baton", "sword", "railway", "neon", "leaf", "needle"]
    static let numeralStyles = ["none", "arabic", "roman", "orbit"]
    static let glyphStyles = ["editorial", "splitFlap", "neon", "lcd", "brutalist", "liquid", "poster"]
    static let digitalLayouts = ["inline", "stacked", "poster", "corner"]
    static let surfaces = ["glass", "paper", "metal", "enamel", "fog", "grain"]
    static let finishes = ["matte", "gloss", "glow"]
    static let motifs = ["none", "stars", "waves", "grid", "foliage", "rays", "halftone"]
    static let typefaces = ["sans", "serif", "mono", "rounded", "display"]
}
