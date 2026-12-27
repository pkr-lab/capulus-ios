import SwiftUI

struct OnlineStatusRow: View {
    let isOnline: Bool?
    var offlineText = "Nicht erreichbar"
    var offlineColor = Theme.statusBad
    var isBusy = false

    var body: some View {
        HStack(spacing: 6) {
            StatusDot(color: color)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textMuted)
            Spacer()
            if isBusy {
                ProgressView().tint(Theme.textPrimary)
            }
        }
    }

    private var color: Color {
        guard let isOnline else { return Theme.textMuted }
        return isOnline ? Theme.statusGood : offlineColor
    }

    private var text: String {
        guard let isOnline else { return "Status unbekannt" }
        return isOnline ? "Online" : offlineText
    }
}

private struct SettingsButtonModifier: ViewModifier {
    @State private var showingSettings = false

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
    }
}

extension View {
    func settingsButton() -> some View {
        modifier(SettingsButtonModifier())
    }
}
