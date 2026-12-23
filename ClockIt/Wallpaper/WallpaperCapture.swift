import AppKit
import Foundation

enum WallpaperCapture {
    static func currentImage() -> NSImage? {
        if let url = currentURL(), let image = NSImage(contentsOf: url) {
            return image
        }
        return nil
    }

    static func currentURL() -> URL? {
        if let screen = NSScreen.main, let url = NSWorkspace.shared.desktopImageURL(for: screen), FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        for screen in NSScreen.screens {
            if let url = NSWorkspace.shared.desktopImageURL(for: screen), FileManager.default.fileExists(atPath: url.path) {
                return url
            }
        }
        return urlFromWallpaperStore()
    }

    static func jpegData(from image: NSImage, maxDimension: CGFloat = 1280) -> Data? {
        let size = image.size
        let scale = min(1, maxDimension / max(size.width, size.height, 1))
        let target = NSSize(width: max(size.width * scale, 1), height: max(size.height * scale, 1))
        let scaled = NSImage(size: target)
        scaled.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: target), from: NSRect(origin: .zero, size: size), operation: .copy, fraction: 1)
        scaled.unlockFocus()
        guard let tiff = scaled.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff) else { return nil }
        return bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.72])
    }

    private static func urlFromWallpaperStore() -> URL? {
        let plist = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/com.apple.wallpaper/Store/Index.plist")
        guard let data = try? Data(contentsOf: plist),
              let root = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            return nil
        }
        if let url = firstImageURL(in: root["Displays"]) { return url }
        if let url = firstImageURL(in: root["Spaces"]) { return url }
        if let url = firstImageURL(in: root["SystemDefault"]) { return url }
        return firstImageURL(in: root["AllSpacesAndDisplays"])
    }

    private static func firstImageURL(in value: Any?) -> URL? {
        if let dict = value as? [String: Any] {
            if let files = dict["Files"] as? [[String: Any]] {
                for file in files {
                    if let relative = file["relative"] as? String, let url = URL(string: relative), url.isFileURL,
                       FileManager.default.fileExists(atPath: url.path) {
                        return url
                    }
                }
            }
            for nested in dict.values {
                if let url = firstImageURL(in: nested) { return url }
            }
        } else if let array = value as? [Any] {
            for nested in array {
                if let url = firstImageURL(in: nested) { return url }
            }
        }
        return nil
    }
}
