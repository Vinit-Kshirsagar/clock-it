import SwiftUI

struct StudioView: View {
    @EnvironmentObject private var model: StudioModel

    var body: some View {
        GeometryReader { geo in
            ZStack {
                wallpaperLayer
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                LinearGradient(colors: [.black.opacity(0.18), .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                studioContent
                    .padding(20)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .frame(minWidth: 860, minHeight: 680)
        .task { await model.start() }
    }

    private var studioContent: some View {
        VStack(spacing: 12) {
            header
            preview
            caption
            gallery
            Spacer(minLength: 0)
            controls
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var wallpaperLayer: some View {
        Group {
            if let wallpaper = model.wallpaper {
                Image(nsImage: wallpaper)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.black
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("CLOCK IT")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.7))
                Text(model.reading?.title ?? "Wallpaper studio")
                    .font(.system(size: 28, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(model.status)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(2)
                .multilineTextAlignment(.trailing)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .frame(maxWidth: 280, alignment: .trailing)
        }
        .frame(maxWidth: .infinity)
    }

    private var preview: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            ClockFaceView(
                style: model.selected.withFamily(model.family),
                date: context.date,
                uses24Hour: model.uses24Hour,
                showsSeconds: true
            )
            .frame(width: 260, height: 260)
            .shadow(color: .black.opacity(0.35), radius: 30, y: 18)
        }
    }

    private var caption: some View {
        VStack(spacing: 6) {
            Text(model.selected.name)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(model.selected.caption)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: 520)
        }
        .frame(maxWidth: .infinity)
    }

    private var gallery: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(model.styles) { style in
                    Button {
                        model.select(style)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            ClockFaceView(style: style, date: Date(), uses24Hour: model.uses24Hour, showsSeconds: false, compact: true)
                                .frame(width: 112, height: 112)
                            Text(style.name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(style.family.title.uppercased())
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        .padding(10)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(model.selected.id == style.id ? Color.white.opacity(0.8) : Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(maxWidth: .infinity)
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Picker("Family", selection: Binding(get: { model.family }, set: { model.setFamily($0) })) {
                    ForEach(ClockFamily.allCases) { family in
                        Text(family.title).tag(family)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 200)

                Button("Regenerate") {
                    Task { await model.generate() }
                }
                .disabled(model.isGenerating)

                Button("Update Desktop Widget") {
                    model.publishToWidget()
                }
                .keyboardShortcut(.defaultAction)

                Spacer(minLength: 8)

                Button("Refresh Wallpaper") {
                    model.refreshWallpaper()
                }
            }

            HStack(spacing: 10) {
                TextField("Ask for another art style: quieter, art deco, neon rain…", text: $model.prompt)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .onSubmit { Task { await model.iterate() } }

                Button(model.isGenerating ? "Working…" : "Iterate") {
                    Task { await model.iterate() }
                }
                .disabled(model.isGenerating || model.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .fixedSize()
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
