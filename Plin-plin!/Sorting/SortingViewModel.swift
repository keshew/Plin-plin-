import SwiftUI

class SortingViewModel: ObservableObject {
    @Published var currentBall: String = "ball_1"
    @Published var message: String = ""
    @Published var coin = 0
    private let balls = (1...13).map { "ball_\($0)" }
    private let correctBall = "ball_1"

    func nextBall() {
        currentBall = balls.randomElement() ?? "ball1"
        message = ""
        coin += 1
    }

    func swipe(direction: SwipeDirection) {
        switch direction {
        case .right:
            if currentBall == correctBall {
                message = "Верно!"
                nextBall()
            } else {
                withAnimation {
                    message = "Lose!"
                    UserDefaultsManager().addCoins(Double(coin))
                    coin = 0
                }
            }
        case .left:
            if currentBall != correctBall {
                message = "Верно!"
                nextBall()
            } else {
                withAnimation {
                    message = "Lose!"
                    UserDefaultsManager().addCoins(Double(coin))
                    coin = 0
                }
            }
        }
    }

    enum SwipeDirection {
        case left, right
    }
}
