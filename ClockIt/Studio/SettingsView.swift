import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: StudioModel

    var body: some View {
        Form {
            Section("Time") {
                Toggle("Use 24-hour time", isOn: Binding(get: { model.uses24Hour }, set: { model.setUses24Hour($0) }))
            }
            Section("SpaceXSI") {
                SecureField(model.hasAPIKey ? "API key saved" : "Paste XAI_API_KEY", text: $model.apiKeyDraft)
                Button("Save API Key") { model.saveAPIKey() }
                Text("The key stays on this Mac. Wallpaper images are sent only to generate clock styles.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Widget") {
                Text("Choose a style, click Update Desktop Widget, then add Clock It from the macOS widget gallery. Desktop widgets use the system color setting.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(width: 460)
    }
}
