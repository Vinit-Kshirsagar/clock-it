import AppKit
import Foundation
import WidgetKit

enum ClockStore {
    static let appGroupID = "group.com.vinitk.clockit"
    static let styleFile = "selected-style.json"
    static let galleryFile = "style-gallery.json"
    static let wallpaperFile = "wallpaper.jpg"
    static let readingFile = "wallpaper-reading.json"
    static let uses24HourKey = "uses24Hour"

    static var supportURL: URL {
        directory(FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ClockIt", isDirectory: true))
    }

    static var widgetSupportURL: URL {
        directory(FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Containers/com.vinitk.clockit.widget/Data/Library/Application Support/ClockIt", isDirectory: true))
    }

    static var containerURL: URL {
        if let group = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return directory(group)
        }
        return supportURL
    }

    static var writeTargets: [URL] {
        var urls = [supportURL, widgetSupportURL]
        if containerURL != supportURL {
            urls.insert(containerURL, at: 0)
        }
        return urls
    }

    static func save(style: ClockStyle) {
        write(style, to: styleFile)
        reloadWidgets()
    }

    static func loadStyle() -> ClockStyle? {
        read(ClockStyle.self, from: styleFile)
    }

    static func save(gallery: [ClockStyle]) {
        write(gallery, to: galleryFile)
    }

    static func loadGallery() -> [ClockStyle] {
        read([ClockStyle].self, from: galleryFile) ?? []
    }

    static func save(reading: WallpaperReading) {
        write(reading, to: readingFile)
    }

    static func loadReading() -> WallpaperReading? {
        read(WallpaperReading.self, from: readingFile)
    }

    static func saveWallpaper(_ image: NSImage) {
        guard let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.86]) else { return }
        for folder in writeTargets {
            try? jpeg.write(to: folder.appendingPathComponent(wallpaperFile), options: .atomic)
        }
        reloadWidgets()
    }

    static func loadWallpaper() -> NSImage? {
        for folder in writeTargets {
            let url = folder.appendingPathComponent(wallpaperFile)
            if FileManager.default.fileExists(atPath: url.path), let image = NSImage(contentsOf: url) {
                return image
            }
        }
        return nil
    }

    static var uses24Hour: Bool {
        get {
            if let group = UserDefaults(suiteName: appGroupID), group.object(forKey: uses24HourKey) != nil {
                return group.bool(forKey: uses24HourKey)
            }
            return UserDefaults.standard.bool(forKey: uses24HourKey)
        }
        set {
            UserDefaults(suiteName: appGroupID)?.set(newValue, forKey: uses24HourKey)
            UserDefaults.standard.set(newValue, forKey: uses24HourKey)
            reloadWidgets()
        }
    }

    static func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func write<T: Encodable>(_ value: T, to name: String) {
        do {
            let data = try JSONEncoder.clockIt.encode(value)
            for folder in writeTargets {
                try? data.write(to: folder.appendingPathComponent(name), options: .atomic)
            }
        } catch {
            NSLog("Clock It store write failed: \(error.localizedDescription)")
        }
    }

    private static func read<T: Decodable>(_ type: T.Type, from name: String) -> T? {
        for folder in writeTargets {
            let url = folder.appendingPathComponent(name)
            if let data = try? Data(contentsOf: url), let value = try? JSONDecoder.clockIt.decode(type, from: data) {
                return value
            }
        }
        return nil
    }

    private static func directory(_ url: URL) -> URL {
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

extension JSONEncoder {
    static let clockIt: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()
}

extension JSONDecoder {
    static let clockIt = JSONDecoder()
}
