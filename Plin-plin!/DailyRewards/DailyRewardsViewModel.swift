import SwiftUI

class DailyRewardsViewModel: ObservableObject {
    let contact = DailyRewardsModel()
    @Published var ud = UserDefaultsManager()
    @Published var coins: Double = 0
    @Published var energy = 0
    @Published var rewards: [Reward] = [Reward(item: .coin, count: .ten), Reward(item: .energy, count: .two), Reward(item: .coin, count: .fifteen), Reward(item: .energy, count: .three),
                                        Reward(item: .coin, count: .twenty), Reward(item: .energy, count: .four), Reward(item: .coin, count: .twentyFive), Reward(item: .energy, count: .five),
                                        Reward(item: .coin, count: .fifty), Reward(item: .energy, count: .ten), Reward(item: .coin, count: .fiftyFive), Reward(item: .energy, count: .eleven),
                                        Reward(item: .coin, count: .sixty), Reward(item: .energy, count: .twelve), Reward(item: .coin, count: .sixtyFive), Reward(item: .energy, count: .thirteen),
                                        Reward(item: .coin, count: .seventy), Reward(item: .energy, count: .ten), Reward(item: .coin, count: .oneHundredForty), Reward(item: .energy, count: .twenty),
                                        Reward(item: .coin, count: .oneHundredFortyFive), Reward(item: .energy, count: .twentyOne), Reward(item: .coin, count: .oneHundredFifty), Reward(item: .energy, count: .twentyTwo),
                                        Reward(item: .coin, count: .oneHundredFiftyFive), Reward(item: .energy, count: .twentyThree), Reward(item: .coin, count: .oneHundredSixty), Reward(item: .energy, count: .twentyFourth),
                                        Reward(item: .coin, count: .threeHundredTwenty), Reward(item: .energy, count: .fortyEight), Reward(item: .coin, count: .threeHundredTwentyFive), Reward(item: .energy, count: .fortyNine)]
    
    private let gotKey = "gotRewards"
    private let lastRewardDateKey = "lastRewardDate"
    
    var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: coins)) ?? "\(coins)"
    }
    
    func daysPassedSinceLastReward() -> Int {
        if let lastDate = UserDefaults.standard.object(forKey: lastRewardDateKey) as? Date {
            return UserDefaultsManager().daysPassed(since: lastDate)
        }
        return 0
    }
    
    func updateLastRewardDate() {
        UserDefaults.standard.set(Date(), forKey: lastRewardDateKey)
    }
    
    init() {
        loadGotStatus()
        self.coins = UserDefaultsManager.shared.getCoins()
        self.energy = UserDefaultsManager.shared.getEnergy()
    }
    
    func loadGotStatus() {
        if let data = UserDefaults.standard.data(forKey: gotKey),
           let savedStatus = try? JSONDecoder().decode([Bool].self, from: data),
           savedStatus.count == rewards.count {
            for (index, isGot) in savedStatus.enumerated() {
                rewards[index].isGot = isGot
            }
        }
    }
    
    func saveGotStatus() {
        let statusArray = rewards.map { $0.isGot }
        if let data = try? JSONEncoder().encode(statusArray) {
            UserDefaults.standard.set(data, forKey: gotKey)
        }
    }
    
    func getReward(at index: Int) {
        guard index < rewards.count && !rewards[index].isGot else { return }
        
        let reward = rewards[index]
        print("Бонус получен: \(reward.item) \(reward.count.rawValue)")
        
        switch reward.item {
        case .coin:
            UserDefaultsManager.shared.addCoins(Double(reward.count.rawValue))
        case .energy:
            UserDefaultsManager.shared.addEnergy(reward.count.rawValue)
        }
        
        updateLastRewardDate()
        rewards[index].isGot = true
        saveGotStatus()
        
        NotificationCenter.default.post(name: Notification.Name("UserResourcesUpdated"), object: nil)
    }
    
    func daysSinceStart() -> Int {
        if let startDate = UserDefaults.standard.object(forKey: "startDate") as? Date {
            return UserDefaultsManager().daysPassed(since: startDate)
        } else {
            let today = Date()
            UserDefaults.standard.set(today, forKey: "startDate")
            return 0
        }
    }

    func canClaimReward(at index: Int) -> Bool {
        return daysSinceStart() >= index && !rewards[index].isGot
    }

    func claimAllAvailableRewards() {
        let days = daysSinceStart()
        for index in 0..<rewards.count {
            if days >= index && !rewards[index].isGot {
                getReward(at: index)
            }
        }
    }

}
