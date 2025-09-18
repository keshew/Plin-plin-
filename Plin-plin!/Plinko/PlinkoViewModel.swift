import SwiftUI

class PlinkoViewModel: ObservableObject {
    let contact = PlinkoModel()
    @Published var charts: [Chart] = []

    func loadChartData() {
        guard let data = UserDefaults.standard.data(forKey: "chartEntries") else {
            charts = []
            return
        }
        if let decoded = try? JSONDecoder().decode([Chart].self, from: data) {
            charts = decoded
        } else {
            charts = []
        }
    }
}
