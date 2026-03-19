import SwiftUI

@main
struct GeoZApp: App {
    @State private var themeManager: ThemeManager
    @State private var authViewModel: AuthViewModel
    @State private var homeViewModel: HomeViewModel

    init() {
        let themeManager = ThemeManager(mode: .night, followsSystem: false)
        let authViewModel = AuthViewModel()
        _themeManager = State(initialValue: themeManager)
        _authViewModel = State(initialValue: authViewModel)
        _homeViewModel = State(initialValue: HomeViewModel(themeManager: themeManager))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                homeViewModel: homeViewModel,
                authViewModel: authViewModel,
                themeManager: themeManager
            )
            .preferredColorScheme(themeManager.colorSchemeOverride)
        }
    }
}
