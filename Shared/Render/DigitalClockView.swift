import SwiftUI

struct DigitalClockView: View {
    let style: ClockStyle
    let date: Date
    var uses24Hour: Bool
    var showsSeconds: Bool
    var compact: Bool

    var body: some View {
        let pair = ClockTime.hourMinute(date, uses24Hour: uses24Hour)
        let ink = Color(hex: style.palette.ink)
        let accent = Color(hex: style.palette.accent)
        VStack(spacing: compact ? 6 : 10) {
            switch style.digital.glyphStyle {
            case "splitFlap":
                splitFlap(pair: pair, ink: ink, accent: accent)
            case "neon":
                neon(pair: pair, accent: accent)
            case "lcd":
                lcd(ink: ink, accent: accent)
            case "brutalist":
                brutalist(pair: pair, ink: ink)
            case "liquid":
                liquid(pair: pair, ink: ink, accent: accent)
            case "poster":
                poster(pair: pair, ink: ink, accent: accent)
            default:
                editorial(ink: ink, accent: accent)
            }
            if style.digital.showDate {
                Text(ClockTime.dateLine(date))
                    .font(.clock(style.typeface, size: compact ? 9 : 11, weight: .medium))
                    .tracking(1.6)
                    .foregroundStyle(Color(hex: style.palette.muted))
            }
        }
        .padding(compact ? 12 : 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func editorial(ink: Color, accent: Color) -> some View {
        VStack(spacing: 2) {
            Text(ClockTime.digitalString(date, uses24Hour: uses24Hour, showsSeconds: false))
                .font(.clock(style.typeface == "sans" ? "serif" : style.typeface, size: compact ? 42 : 64, weight: .semibold))
                .foregroundStyle(ink)
            Rectangle()
                .fill(accent)
                .frame(width: compact ? 48 : 72, height: 2)
        }
    }

    private func splitFlap(pair: (String, String), ink: Color, accent: Color) -> some View {
        HStack(spacing: 8) {
            flap(pair.0, ink: ink, accent: accent)
            Text(":")
                .font(.clock("mono", size: compact ? 28 : 40, weight: .bold))
                .foregroundStyle(accent)
            flap(pair.1, ink: ink, accent: accent)
        }
    }

    private func flap(_ text: String, ink: Color, accent: Color) -> some View {
        Text(text)
            .font(.clock("mono", size: compact ? 30 : 44, weight: .bold))
            .foregroundStyle(ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: style.palette.face).opacity(0.9))
                    .overlay(alignment: .center) {
                        Rectangle().fill(accent.opacity(0.35)).frame(height: 1)
                    }
            )
    }

    private func neon(pair: (String, String), accent: Color) -> some View {
        Text("\(pair.0):\(pair.1)")
            .font(.clock("rounded", size: compact ? 40 : 62, weight: .bold))
            .foregroundStyle(accent)
            .shadow(color: Color(hex: style.palette.glow), radius: 12)
            .shadow(color: accent.opacity(0.8), radius: 22)
    }

    private func lcd(ink: Color, accent: Color) -> some View {
        Text(ClockTime.digitalString(date, uses24Hour: true, showsSeconds: showsSeconds))
            .font(.clock("mono", size: compact ? 28 : 40, weight: .medium))
            .foregroundStyle(accent)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(ink.opacity(0.2), lineWidth: 1)
            )
    }

    private func brutalist(pair: (String, String), ink: Color) -> some View {
        VStack(alignment: .leading, spacing: -8) {
            Text(pair.0)
                .font(.clock("sans", size: compact ? 52 : 78, weight: .black))
            Text(pair.1)
                .font(.clock("sans", size: compact ? 52 : 78, weight: .black))
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func liquid(pair: (String, String), ink: Color, accent: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(pair.0)
                .font(.clock("rounded", size: compact ? 46 : 68, weight: .ultraLight))
            Text(pair.1)
                .font(.clock("rounded", size: compact ? 46 : 68, weight: .semibold))
                .foregroundStyle(accent)
        }
        .foregroundStyle(ink)
    }

    private func poster(pair: (String, String), ink: Color, accent: Color) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(pair.0)
                .font(.clock("display", size: compact ? 54 : 80, weight: .bold))
            Text(pair.1)
                .font(.clock("display", size: compact ? 28 : 40, weight: .medium))
                .foregroundStyle(accent)
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}
