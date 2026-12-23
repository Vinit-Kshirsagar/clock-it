import SwiftUI

struct AnalogClockView: View {
    let style: ClockStyle
    let date: Date
    var showsSeconds: Bool
    var compact: Bool

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                face(side: side)
                ticks(side: side)
                numerals(side: side)
                hands(side: side)
                Circle()
                    .fill(Color(hex: style.palette.accent))
                    .frame(width: side * 0.045, height: side * 0.045)
                    .shadow(color: Color(hex: style.palette.glow).opacity(style.materials.finish == "glow" ? 0.8 : 0.2), radius: 6)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .padding(compact ? 10 : 18)
    }

    @ViewBuilder
    private func face(side: CGFloat) -> some View {
        let fill = Color(hex: style.palette.face).opacity(style.materials.surface == "glass" ? 0.42 : 0.78)
        let stroke = Color(hex: style.palette.ink).opacity(0.28)
        switch style.analog.faceShape {
        case "squircle":
            RoundedRectangle(cornerRadius: side * 0.22, style: .continuous)
                .fill(fill)
                .overlay(RoundedRectangle(cornerRadius: side * 0.22, style: .continuous).stroke(stroke, lineWidth: 1.2))
                .frame(width: side * 0.86, height: side * 0.86)
        case "hex":
            Hexagon()
                .fill(fill)
                .overlay(Hexagon().stroke(stroke, lineWidth: 1.2))
                .frame(width: side * 0.88, height: side * 0.88)
        case "arch":
            ArchFace()
                .fill(fill)
                .overlay(ArchFace().stroke(stroke, lineWidth: 1.2))
                .frame(width: side * 0.82, height: side * 0.9)
        case "portal":
            Circle()
                .stroke(Color(hex: style.palette.accent).opacity(0.55), lineWidth: side * 0.035)
                .frame(width: side * 0.9, height: side * 0.9)
                .background(Circle().fill(fill).frame(width: side * 0.78, height: side * 0.78))
        default:
            Circle()
                .fill(fill)
                .overlay(Circle().stroke(stroke, lineWidth: 1.2))
                .frame(width: side * 0.88, height: side * 0.88)
        }
    }

    private func ticks(side: CGFloat) -> some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = side * 0.38
            let ink = Color(hex: style.palette.ink)
            let accent = Color(hex: style.palette.accent)
            for i in 0..<60 {
                let angle = Double(i) * 6 - 90
                let major = i % 5 == 0
                switch style.analog.tickStyle {
                case "none":
                    continue
                case "dots", "constellation":
                    if style.analog.tickStyle == "constellation" && !major { continue }
                    let r: CGFloat = major ? 3.4 : 1.5
                    let point = pointOnCircle(center: center, radius: radius, angle: angle)
                    context.fill(Path(ellipseIn: CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2)), with: .color(major ? accent : ink.opacity(0.7)))
                case "stained":
                    if !major { continue }
                    var path = Path()
                    let inner = pointOnCircle(center: center, radius: radius - 16, angle: angle)
                    let outer = pointOnCircle(center: center, radius: radius + 2, angle: angle)
                    path.move(to: inner)
                    path.addLine(to: outer)
                    context.stroke(path, with: .color(i % 10 == 0 ? accent : ink.opacity(0.8)), lineWidth: 3)
                case "roman":
                    if !major { continue }
                    fallthrough
                default:
                    var path = Path()
                    let inner = pointOnCircle(center: center, radius: radius - (major ? 14 : 7), angle: angle)
                    let outer = pointOnCircle(center: center, radius: radius, angle: angle)
                    path.move(to: inner)
                    path.addLine(to: outer)
                    context.stroke(path, with: .color(major ? accent : ink.opacity(0.55)), lineWidth: major ? 2.2 : 1)
                }
            }
        }
    }

    @ViewBuilder
    private func numerals(side: CGFloat) -> some View {
        if style.analog.numeralStyle != "none" {
            let labels = numeralLabels
            ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                let angle = Double(index) * 30 - 90
                Text(label)
                    .font(.clock(style.typeface, size: compact ? 9 : 12, weight: .semibold))
                    .foregroundStyle(Color(hex: style.palette.ink).opacity(0.86))
                    .offset(
                        x: cos(angle * Double.pi / 180) * side * 0.29,
                        y: sin(angle * Double.pi / 180) * side * 0.29
                    )
            }
        }
    }

    private var numeralLabels: [String] {
        switch style.analog.numeralStyle {
        case "roman":
            return ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
        case "orbit":
            return ["12", "·", "2", "·", "4", "·", "6", "·", "8", "·", "10", "·"]
        default:
            return ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"]
        }
    }

    private func hands(side: CGFloat) -> some View {
        ZStack {
            hand(length: side * 0.22, width: handWidth(hour: true, side: side), color: Color(hex: style.palette.ink), angle: ClockTime.hourAngle(date))
            hand(length: side * 0.32, width: handWidth(hour: false, side: side), color: Color(hex: style.palette.accent), angle: ClockTime.minuteAngle(date))
            if showsSeconds {
                hand(length: side * 0.35, width: 1.4, color: Color(hex: style.palette.glow), angle: ClockTime.secondAngle(date))
            }
        }
    }

    private func handWidth(hour: Bool, side: CGFloat) -> CGFloat {
        switch style.analog.handStyle {
        case "needle": return hour ? 2.2 : 1.6
        case "sword": return hour ? side * 0.028 : side * 0.02
        case "railway": return hour ? 5 : 3.4
        case "neon": return hour ? 4.2 : 3
        case "leaf": return hour ? 6 : 4
        default: return hour ? 4.4 : 3
        }
    }

    private func hand(length: CGFloat, width: CGFloat, color: Color, angle: Angle) -> some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: length)
            .shadow(color: style.analog.handStyle == "neon" ? color.opacity(0.9) : .clear, radius: 8)
            .offset(y: -length / 2)
            .rotationEffect(angle)
    }

    private func pointOnCircle(center: CGPoint, radius: CGFloat, angle: Double) -> CGPoint {
        CGPoint(
            x: center.x + cos(angle * Double.pi / 180) * radius,
            y: center.y + sin(angle * Double.pi / 180) * radius
        )
    }
}

struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        var path = Path()
        for i in 0..<6 {
            let angle = Double(i) * 60 - 90
            let point = CGPoint(x: c.x + cos(angle * Double.pi / 180) * r, y: c.y + sin(angle * Double.pi / 180) * r)
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

struct ArchFace: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
