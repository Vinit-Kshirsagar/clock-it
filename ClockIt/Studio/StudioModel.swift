import AppKit
import Combine
import Foundation
import SwiftUI

@MainActor
final class StudioModel: ObservableObject {
    @Published var wallpaper: NSImage?
    @Published var wallpaperURL: URL?
    @Published var reading: WallpaperReading?
    @Published var styles: [ClockStyle] = []
    @Published var selected: ClockStyle = FallbackStyles.defaultStyles()[0]
    @Published var family: ClockFamily = .analog
    @Published var prompt: String = ""
    @Published var isGenerating = false
    @Published var status = "Reading your wallpaper"
    @Published var uses24Hour = ClockStore.uses24Hour
    @Published var apiKeyDraft = ""
    @Published var hasAPIKey = APIKeyStore.load() != nil

    func start() async {
        refreshWallpaper()
        if let saved = ClockStore.loadStyle() {
            selected = saved
            family = saved.family
        }
        let gallery = ClockStore.loadGallery()
        if gallery.isEmpty || gallery.contains(where: { $0.id.hasPrefix("fallback-") }) {
            await generate()
        } else {
            styles = gallery
            reading = ClockStore.loadReading()
            if ClockStore.loadStyle() == nil, let first = gallery.first {
                select(first)
            }
            status = reading?.mood ?? "Ready"
        }
        publishToWidget()
    }

    func refreshWallpaper() {
        wallpaperURL = WallpaperCapture.currentURL()
        wallpaper = WallpaperCapture.currentImage() ?? ClockStore.loadWallpaper()
        if let wallpaper {
            ClockStore.saveWallpaper(wallpaper)
        }
        hasAPIKey = APIKeyStore.load() != nil
    }

    func generate() async {
        isGenerating = true
        status = hasAPIKey ? "Designing clocks from your wallpaper" : "Using local wallpaper styles"
        refreshWallpaper()
        let batch = await StyleDirector.generate(wallpaper: wallpaper, family: nil)
        reading = batch.reading
        styles = batch.styles
        ClockStore.save(gallery: batch.styles)
        ClockStore.save(reading: batch.reading)
        if let match = batch.styles.first(where: { $0.family == family }) ?? batch.styles.first {
            select(match)
        }
        isGenerating = false
        status = batch.reading.mood
    }

    func iterate() async {
        let request = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !request.isEmpty else { return }
        isGenerating = true
        status = "Iterating \(selected.name)"
        let next = await StyleDirector.iterate(
            current: selected.withFamily(family),
            wallpaper: wallpaper,
            reading: reading,
            prompt: request,
            family: family
        )
        styles.insert(next, at: 0)
        ClockStore.save(gallery: styles)
        select(next)
        prompt = ""
        isGenerating = false
        status = next.caption
    }

    func select(_ style: ClockStyle) {
        selected = style.withFamily(family == style.family ? style.family : family)
        if family != style.family {
            family = style.family
            selected = style
        }
        ClockStore.save(style: selected)
    }

    func setFamily(_ family: ClockFamily) {
        self.family = family
        selected = selected.withFamily(family)
        ClockStore.save(style: selected)
    }

    func publishToWidget() {
        ClockStore.save(style: selected.withFamily(family))
        if let wallpaper {
            ClockStore.saveWallpaper(wallpaper)
        }
        ClockStore.reloadWidgets()
        status = "Desktop widget updated. Add Clock It from Edit Widgets on the desktop."
    }

    func saveAPIKey() {
        APIKeyStore.save(apiKeyDraft)
        hasAPIKey = APIKeyStore.load() != nil
        apiKeyDraft = ""
    }

    func setUses24Hour(_ value: Bool) {
        uses24Hour = value
        ClockStore.uses24Hour = value
    }
}
