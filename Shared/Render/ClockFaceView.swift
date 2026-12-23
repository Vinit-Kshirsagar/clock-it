import SwiftUI

struct ClockFaceView: View {
    let style: ClockStyle
    let date: Date
    var uses24Hour: Bool = false
    var showsSeconds: Bool = true
    var compact: Bool = false

    var body: some View {
        ZStack {
            ClockBackdrop(style: style)
            switch style.family {
            case .analog:
                AnalogClockView(style: style, date: date, showsSeconds: showsSeconds && style.analog.showSeconds, compact: compact)
            case .digital:
                DigitalClockView(style: style, date: date, uses24Hour: uses24Hour, showsSeconds: showsSeconds && style.digital.showSeconds, compact: compact)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: compact ? 22 : 28, style: .continuous))
    }
}

struct ClockBackdrop: View {
    let style: ClockStyle

    var body: some View {
        let palette = style.palette
        ZStack {
            LinearGradient(
                colors: [Color(hex: palette.background), Color(hex: palette.face)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            OrnamentLayer(style: style)
            materialOverlay
        }
    }

    @ViewBuilder
    private var materialOverlay: some View {
        switch style.materials.surface {
        case "glass":
            LinearGradient(colors: [.white.opacity(0.18), .clear, .white.opacity(0.06)], startPoint: .top, endPoint: .bottom)
        case "paper":
            Color(hex: style.palette.face).opacity(0.18)
        case "metal":
            LinearGradient(colors: [.white.opacity(0.12), .clear, .black.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "fog":
            RadialGradient(colors: [Color(hex: style.palette.glow).opacity(0.22), .clear], center: .center, startRadius: 10, endRadius: 180)
        case "grain":
            Color.white.opacity(0.04)
        default:
            EmptyView()
        }
    }
}

struct OrnamentLayer: View {
    let style: ClockStyle

    var body: some View {
        Canvas { context, size in
            let density = max(0.05, min(style.ornament.density, 1))
            let accent = Color(hex: style.palette.accent).opacity(0.28 + density * 0.25)
            let glow = Color(hex: style.palette.glow).opacity(0.18 + density * 0.2)
            switch style.ornament.motif {
            case "stars":
                for i in 0..<Int(18 * density + 6) {
                    let x = CGFloat((i * 47) % 100) / 100 * size.width
                    let y = CGFloat((i * 83) % 100) / 100 * size.height
                    let r = CGFloat(1.2 + Double(i % 3))
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)), with: .color(glow))
                }
            case "waves":
                var path = Path()
                path.move(to: CGPoint(x: 0, y: size.height * 0.72))
                for x in stride(from: 0, through: size.width, by: 6) {
                    let wave = sin(Double(x / size.width) * Double.pi * 4) * 10 * density
                    let y = size.height * 0.72 + CGFloat(wave)
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                context.stroke(path, with: .color(accent), lineWidth: 1.4)
            case "grid":
                let step = max(14, 28 - density * 10)
                var path = Path()
                for x in stride(from: 0, through: size.width, by: step) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                for y in stride(from: 0, through: size.height, by: step) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(path, with: .color(accent.opacity(0.35)), lineWidth: 0.6)
            case "foliage":
                for i in 0..<Int(8 * density + 3) {
                    let x = CGFloat((i * 37) % 90) / 100 * size.width
                    let y = CGFloat((i * 61) % 90) / 100 * size.height
                    var leaf = Path()
                    leaf.addEllipse(in: CGRect(x: x, y: y, width: 18, height: 8))
                    context.fill(leaf, with: .color(accent.opacity(0.35)))
                }
            case "rays":
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                for i in 0..<12 {
                    var ray = Path()
                    let angle = Double(i) / 12 * Double.pi * 2
                    ray.move(to: center)
                    ray.addLine(to: CGPoint(x: center.x + cos(angle) * size.width, y: center.y + sin(angle) * size.height))
                    context.stroke(ray, with: .color(glow.opacity(0.25)), lineWidth: 1)
                }
            case "halftone":
                let step: CGFloat = 10
                for x in stride(from: 4, through: size.width, by: step) {
                    for y in stride(from: 4, through: size.height, by: step) {
                        let r = 1.1 + density
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)), with: .color(accent.opacity(0.22)))
                    }
                }
            default:
                break
            }
        }
        .allowsHitTesting(false)
    }
}

enum ClockTime {
    static func hourAngle(_ date: Date) -> Angle {
        let comps = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
        let hour = Double((comps.hour ?? 0) % 12)
        let minute = Double(comps.minute ?? 0)
        let second = Double(comps.second ?? 0)
        return .degrees((hour + minute / 60 + second / 3600) * 30)
    }

    static func minuteAngle(_ date: Date) -> Angle {
        let comps = Calendar.current.dateComponents([.minute, .second], from: date)
        let minute = Double(comps.minute ?? 0)
        let second = Double(comps.second ?? 0)
        return .degrees((minute + second / 60) * 6)
    }

    static func secondAngle(_ date: Date) -> Angle {
        let second = Double(Calendar.current.component(.second, from: date))
        return .degrees(second * 6)
    }

    static func digitalString(_ date: Date, uses24Hour: Bool, showsSeconds: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        if uses24Hour {
            formatter.dateFormat = showsSeconds ? "HH:mm:ss" : "HH:mm"
        } else {
            formatter.dateFormat = showsSeconds ? "h:mm:ss" : "h:mm"
        }
        return formatter.string(from: date)
    }

    static func hourMinute(_ date: Date, uses24Hour: Bool) -> (String, String) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = uses24Hour ? "HH" : "h"
        let hour = formatter.string(from: date)
        formatter.dateFormat = "mm"
        return (hour, formatter.string(from: date))
    }

    static func dateLine(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: date).uppercased()
    }
}
