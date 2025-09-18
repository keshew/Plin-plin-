import SwiftUI

class MainViewModel: ObservableObject {
    let contact = MainModel()
    @Published var currentIndex = 0
    @Published var ud = UserDefaultsManager()
    @Published var coins: Double = 0
    @Published var energy = 0
    @Published var bg = UserDefaultsManager.shared.getSelectedBackgroundName()
    
    var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: coins)) ?? "\(coins)"
    }
    
    init() {
        NotificationCenter.default.addObserver(forName: Notification.Name("UserResourcesUpdated"), object: nil, queue: .main) { _ in
            self.coins = UserDefaultsManager.shared.getCoins()
            self.energy = UserDefaultsManager.shared.getEnergy()
            self.bg = UserDefaultsManager.shared.getSelectedBackgroundName()
        }
    }
}
