import SwiftUI

struct SettingsView: View {
    @AppStorage("appearance") private var appearance: Appearance = .system
    @AppStorage("deletionThreshold") private var deletionThreshold: Int = 10

    let thresholdOptions = [10, 20, 30, 40, 50, 100]

    var body: some View {
        List {
            // MARK: - Appearance Settings
            Section(header: Text(LocalizedStringKey("settings.appearance"))) {
                Picker(selection: $appearance, label: Text(LocalizedStringKey("settings.appearance"))) {
                    Text(LocalizedStringKey("settings.appearance.light"))
                        .tag(Appearance.light)
                    Text(LocalizedStringKey("settings.appearance.dark"))
                        .tag(Appearance.dark)
                    Text(LocalizedStringKey("settings.appearance.system"))
                        .tag(Appearance.system)
                }
                .pickerStyle(SegmentedPickerStyle())
                .onChange(of: appearance) {
                    updateAppearance()
                }
            }

            // MARK: - Deletion Threshold
            Section(header: Text(LocalizedStringKey("settings.deletionThreshold"))) {
                Picker(selection: $deletionThreshold, label: Text(LocalizedStringKey("settings.deletionThreshold"))) {
                    ForEach(thresholdOptions, id: \.self) { option in
                        Text("\(option)").tag(option)
                    }
                }
                .pickerStyle(MenuPickerStyle())
            }

            // MARK: - About Section
            Section(header: Text(LocalizedStringKey("settings.about"))) {
                // App Version
                HStack {
                    Text(LocalizedStringKey("settings.version"))
                        .foregroundColor(.gray)
                    Spacer()
                    Text(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown")
                        .foregroundColor(.gray)
                }
                // Privacy Policy Link
                Link(destination: URL(string: "https://kevintamme.com/")!) {
                    Text(LocalizedStringKey("settings.privacy"))
                }
                .foregroundColor(.orange)
                // Contact Support Link
                Link(destination: URL(string: "mailto:kevintamme@icloud.com")!) {
                    Text(LocalizedStringKey("settings.contact"))
                }
                .foregroundColor(.orange)
            }
        }
        .navigationTitle(LocalizedStringKey("settings.title"))
    }

    // MARK: - Update Appearance
    // Used to update the app's appearance based on user selection
    private func updateAppearance() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        guard let window = windowScene.windows.first else { return }

        switch appearance {
        case .light:
            window.overrideUserInterfaceStyle = .light
        case .dark:
            window.overrideUserInterfaceStyle = .dark
        case .system:
            window.overrideUserInterfaceStyle = .unspecified
        }
    }
}

enum Appearance: String, CaseIterable, Identifiable {
    case light, dark, system

    var id: String { self.rawValue }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SettingsView()
        }
    }
}
