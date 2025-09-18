import SwiftUI

class GamePlinkoViewModel: ObservableObject {
    let contact = GamePlinkoModel()
    @Published var currentIndex = 0
    
    func createGameScene(gameData: GameData) -> GameSpriteKit {
        let scene = GameSpriteKit()
        scene.game  = gameData
        return scene
    }
}
