import SwiftUI

@main
struct Plin_plin_App: App {
    @State var ud = UserDefaultsManager()
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .onAppear {
                    ud.checkAndSetFirstLaunch()
                    ud.restoreEnergyIfNeeded()
                }
        }
    }
}
