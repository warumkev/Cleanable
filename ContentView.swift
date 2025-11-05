import SwiftUI
import PhotosUI
import Photos

struct ContentView: View {
    var body: some View {
        TabView {
            Tab(LocalizedStringKey("tab.gallery"), systemImage: "photo.on.rectangle") {
                GalleryView()
            }
            Tab(LocalizedStringKey("tab.settings"), systemImage: "gear") {
                SettingsView()
            }
        }
        .accentColor(.orange)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
