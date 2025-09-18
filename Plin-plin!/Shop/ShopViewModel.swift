import SwiftUI

struct BackgroundImage: Codable {
    var name: String
    var isLocked: Bool
    var isSelected: Bool = false
}

class ShopViewModel: ObservableObject {
    let contact = ShopModel()
    @Published var ud = UserDefaultsManager()
    @Published var coins: Double = 0
    @Published var energy = 0
    
    @Published var bg = [BackgroundImage(name: "bg1", isLocked: false, isSelected: true),BackgroundImage(name: "bg2", isLocked: true),BackgroundImage(name: "bg3", isLocked: true),BackgroundImage(name: "bg4", isLocked: true),BackgroundImage(name: "bg5", isLocked: true),BackgroundImage(name: "bg6", isLocked: true),BackgroundImage(name: "bg7", isLocked: true),BackgroundImage(name: "bg8", isLocked: true),BackgroundImage(name: "bg9", isLocked: true),BackgroundImage(name: "bg10", isLocked: true),BackgroundImage(name: "bg11", isLocked: true),BackgroundImage(name: "bg12", isLocked: true)]
    
    private let bgKey = "shopBackgrounds"
    
    var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: coins)) ?? "\(coins)"
    }
    
    init() {
        self.coins = UserDefaultsManager.shared.getCoins()
        self.energy = UserDefaultsManager.shared.getEnergy()
        loadBgState()
    }
    
    func saveBgState() {
        if let data = try? JSONEncoder().encode(bg) {
            UserDefaults.standard.set(data, forKey: bgKey)
        }
    }
    
    func loadBgState() {
        if let data = UserDefaults.standard.data(forKey: bgKey),
           let savedBg = try? JSONDecoder().decode([BackgroundImage].self, from: data) {
            bg = savedBg
        }
    }
    
    func openRandomLockedBackground() {
        let lockedIndices = bg.enumerated().filter { $0.element.isLocked }.map { $0.offset }
        guard !lockedIndices.isEmpty else { return }
        
        let randomIndex = lockedIndices.randomElement()!
        
        bg[randomIndex].isLocked = false
        
        for i in bg.indices {
            bg[i].isSelected = false
        }
        
        bg[randomIndex].isSelected = true
        saveBgState()
    }
}
