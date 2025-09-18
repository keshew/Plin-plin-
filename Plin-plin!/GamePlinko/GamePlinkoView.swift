import SwiftUI
import SpriteKit
import Combine
import CoreGraphics

enum RiskLevel {
    case low
    case normal
    case high
}

enum BetMode {
    case auto
    case manual
}

class GameData: ObservableObject {
    @Published var riskLevel: RiskLevel = .low
    @Published var betMode: BetMode = .auto
    @Published var reward = 0.0
    @Published var bet = 1
    @Published var numberOfBets = 10
    @Published var balance = Int(UserDefaultsManager().getCoins())
    @Published var isPlayTapped = false
    @Published var labels = ["x5.6", "x2.1", "x1.1", "x1", "x0.5", "x1", "x1.1", "x2.1", "x5.6"]
    
    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: balance)) ?? "\(balance)"
    }
    
    var formattedBet: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: bet)) ?? "\(bet)"
    }
    
    var labelsUpdatePublisher = PassthroughSubject<[String], Never>()
    
    func updateLabels(newLabels: [String]) {
        self.labels = newLabels
        labelsUpdatePublisher.send(newLabels)
    }
    
    var createBallPublisher = PassthroughSubject<Void, Never>()

     func playButtonTapped() {
         isPlayTapped = true
         createBallPublisher.send(())
     }
    
    var createBallPublisher2 = PassthroughSubject<Void, Never>()

     func playButtonTapped2() {
         isPlayTapped = true
         createBallPublisher2.send(())
     }
}

class GameSpriteKit: SKScene, SKPhysicsContactDelegate {
    var game: GameData?
    var ticketLabels: [SKLabelNode] = []
    var cancellable: AnyCancellable?
    var cancellable2: Set<AnyCancellable> = []
    var ticketNodes: [SKSpriteNode] = []
    var ballNode: SKSpriteNode?
    var ballNodes: [SKSpriteNode?] = []
    let ballCategory: UInt32 = 0x1 << 0
    let obstacleCategory: UInt32 = 0x1 << 1
    let ticketCategory: UInt32 = 0x1 << 2
    let holeCategory: UInt32 = 0x1 << 3
    var processedBalls = Set<SKNode>()

    override func didMove(to view: SKView) {
        physicsWorld.contactDelegate = self
        size = UIScreen.main.bounds.size
        self.backgroundColor = .clear
        createObstacle()
        createTickets()
        subscribeToLabelsUpdates()
        subscribeToCreateBall()
        subscribeToCreateBalls()
    }
    
    func subscribeToLabelsUpdates() {
        guard let game = game else { return }
        cancellable = game.labelsUpdatePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newLabels in
                self?.updateLabels(with: newLabels)
            }
    }
    
    func subscribeToCreateBall() {
         guard let game = game else { return }
         game.createBallPublisher
             .receive(on: DispatchQueue.main)
             .sink { [weak self] in
                 self?.createBall()
             }
             .store(in: &cancellable2)
     }
    
    func subscribeToCreateBalls() {
         guard let game = game else { return }
         game.createBallPublisher2
             .receive(on: DispatchQueue.main)
             .sink { [weak self] in
                 self?.createBalls(count: game.numberOfBets)
             }
             .store(in: &cancellable2)
     }
    
    func createObstacle() {
           let hole = SKSpriteNode(imageNamed: "hole")
        hole.size = CGSize(width: 40, height: size.width > 600 ? 65 : 75)
           hole.position = CGPoint(x: size.width / 2, y: size.height / 1.2)
           addChild(hole)

           let startRowCount = 3
           let numberOfRows = 8
        let obstacleSize = CGSize(width: 13, height: size.width > 600 ? 23 : 25)
           let horizontalSpacing: CGFloat = 25

           for row in 0..<numberOfRows {
               let countInRow = startRowCount + row
               let totalWidth = CGFloat(countInRow) * (obstacleSize.width + horizontalSpacing) - horizontalSpacing
               let xOffset = (size.width - totalWidth) / 2 + obstacleSize.width / 2
               let yPosition = size.height / 1.35 - CGFloat(row) * (obstacleSize.height + (size.width > 600 ? 70 : 30))

               for col in 0..<countInRow {
                   let obstacle = SKSpriteNode(imageNamed: "dot")
                   obstacle.size = obstacleSize
                   let xPosition = xOffset + CGFloat(col) * (obstacleSize.width + horizontalSpacing)
                   obstacle.position = CGPoint(x: xPosition, y: yPosition)

                   obstacle.physicsBody = SKPhysicsBody(circleOfRadius: obstacleSize.width / 3)
                   obstacle.physicsBody?.isDynamic = false
                   obstacle.physicsBody?.categoryBitMask = obstacleCategory
                   obstacle.physicsBody?.contactTestBitMask = ballCategory
                   addChild(obstacle)
               }
           }
       }
    
    func createTickets() {
          let names = ["ticket3", "ticket2", "ticket1", "ticket1", "ticket1", "ticket2", "ticket3", "ticket2", "ticket3"]
          let labels = game!.labels

          let count = names.count
          let obstacleSize = CGSize(width: 40, height: 55)
          let horizontalSpacing: CGFloat = 0
          let totalWidth = CGFloat(count) * (obstacleSize.width + horizontalSpacing) - horizontalSpacing
          let xOffset = (size.width - totalWidth) / 2 + obstacleSize.width / 2
          var yPosition = size.height / 4

        if UIScreen.main.bounds.width > 700, UIScreen.main.bounds.width < 780 {
            yPosition = size.height / 6
        }
        
          ticketNodes.removeAll()
          ticketLabels.removeAll()

          for i in 0..<count {
              let ticket = SKSpriteNode(imageNamed: names[i])
              ticket.size = obstacleSize
              let xPosition = xOffset + CGFloat(i) * (obstacleSize.width + horizontalSpacing)
              ticket.position = CGPoint(x: xPosition, y: yPosition)

              ticket.physicsBody = SKPhysicsBody(rectangleOf: ticket.size)
              ticket.physicsBody?.isDynamic = false
              ticket.physicsBody?.categoryBitMask = ticketCategory
              ticket.physicsBody?.contactTestBitMask = ballCategory
              ticket.name = "ticket_\(i)"

              let label = SKLabelNode(text: labels[i])
              label.fontSize = 15
              label.fontName = "Helvetica-Bold"
              label.fontColor = .black
              label.verticalAlignmentMode = .center
              label.horizontalAlignmentMode = .center
              label.position = CGPoint(x: 0, y: 0)
              label.xScale = 0.7
              label.yScale = 1

              ticket.addChild(label)
              addChild(ticket)

              ticketLabels.append(label)
              ticketNodes.append(ticket)
          }
      }
    
    func createBall() {
        ballNode?.removeFromParent()
        game!.balance -= game!.bet
        
        let ball = SKSpriteNode(imageNamed: "ball_1")
        ball.size = CGSize(width: 15, height: 30)
        ball.position = CGPoint(x: size.width / 1.95, y: size.height / 1.2)

        ball.physicsBody = SKPhysicsBody(circleOfRadius: ball.size.width / 2)
        ball.physicsBody?.isDynamic = true
        ball.physicsBody?.allowsRotation = false
        ball.physicsBody?.categoryBitMask = ballCategory
        ball.physicsBody?.contactTestBitMask = obstacleCategory | ticketCategory | holeCategory
        ball.physicsBody?.collisionBitMask = obstacleCategory | ticketCategory
    
        addChild(ball)
        ballNode = ball
        
        let randomXImpulse = CGFloat.random(in: -0.8...0.5)
        ball.physicsBody?.applyImpulse(CGVector(dx: randomXImpulse, dy: 0))
    }
    
    override func update(_ currentTime: TimeInterval) {
        for ball in ballNodes {
            if let velocity = ball?.physicsBody?.velocity, velocity.length() < 10 {
                let impulseX = CGFloat.random(in: -0.5...0.5)
                ball?.physicsBody?.applyImpulse(CGVector(dx: impulseX, dy: 0))
            }
        }
    }

    func createBalls(count: Int) {
        
        for ball in ballNodes {
            ball?.removeFromParent()
        }
        ballNodes.removeAll()

        let ballSize = CGSize(width: 15, height: 30)
        let startPosition = CGPoint(x: size.width / 2, y: size.height / 1.15)

        for _ in 0..<count {
            game!.balance -= game!.bet
            
            let ball = SKSpriteNode(imageNamed: "ball_1")
            ball.size = ballSize
            ball.position = startPosition

            ball.physicsBody = SKPhysicsBody(circleOfRadius: ball.size.width / 2)
            ball.physicsBody?.isDynamic = true
            ball.physicsBody?.allowsRotation = false
            ball.physicsBody?.categoryBitMask = ballCategory
            ball.physicsBody?.contactTestBitMask = obstacleCategory | ticketCategory | holeCategory
            ball.physicsBody?.collisionBitMask = obstacleCategory | ticketCategory
            ball.physicsBody?.restitution = 0.4
            ball.physicsBody?.friction = 0.3
            ball.physicsBody?.linearDamping = 0.3

            addChild(ball)
            ballNodes.append(ball)

            let randomXImpulse = CGFloat.random(in: -0.5...0.5)
            ball.physicsBody?.applyImpulse(CGVector(dx: randomXImpulse, dy: 0))
        }
    }
    
    func didBegin(_ contact: SKPhysicsContact) {
        let contactMask = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        if contactMask == (ballCategory | ticketCategory) {
            let ticketBody = (contact.bodyA.categoryBitMask == ticketCategory) ? contact.bodyA : contact.bodyB
            let ballBody = (contact.bodyA.categoryBitMask == ballCategory) ? contact.bodyA : contact.bodyB
            guard let ballNode = ballBody.node else { return }

            if processedBalls.contains(ballNode) {
                return
            }
            processedBalls.insert(ballNode)

            if let ticketNode = ticketBody.node as? SKSpriteNode,
               let name = ticketNode.name,
               let indexStr = name.split(separator: "_").last,
               let index = Int(indexStr),
               let gameData = game {

                let payoutString = gameData.labels[index]
                let multiplierString = payoutString.replacingOccurrences(of: "x", with: "")
                if let multiplier = Double(multiplierString) {
                    let bet = gameData.bet
                    let reward = Double(bet) * multiplier
                    let profit = reward - Double(bet)
                    print("Win: \(reward)")
                    gameData.reward = reward
                    if gameData.betMode == .auto {
                        gameData.balance += Int(reward)
                    }

                    let formatter = DateFormatter()
                    formatter.dateFormat = "HH:mm:ss"
                    let timeString = formatter.string(from: Date())

                    let chartEntry = Chart(
                        time: timeString,
                        bet: String(format: "%.2f", Double(bet)),
                        payout: payoutString,
                        profit: String(format: "%+.2f FUN", profit)
                    )

                    saveChartEntry(chartEntry)
                    UserDefaultsManager().setCoins(Double(game!.balance))
                    NotificationCenter.default.post(name: Notification.Name("UserResourcesUpdated"), object: nil)
                }

                ballNode.removeFromParent()
                if let idx = ballNodes.firstIndex(where: { $0 == ballNode }) {
                    ballNodes.remove(at: idx)
                }
            }
        }
    }
    
    func loadChartEntries() -> [Chart] {
        guard let data = UserDefaults.standard.data(forKey: "chartEntries") else { return [] }
        if let entries = try? JSONDecoder().decode([Chart].self, from: data) {
            return entries
        }
        return []
    }
    
    func saveChartEntry(_ entry: Chart) {
        var entries = loadChartEntries()
        entries.append(entry)
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: "chartEntries")
        }
    }
    
    func updateLabels(with newLabels: [String]) {
        for (index, text) in newLabels.enumerated() {
            if index < ticketLabels.count {
                ticketLabels[index].text = text
            }
        }
    }
}

struct Chart: Codable, Identifiable {
    var id = UUID().uuidString
    var time: String
    var bet: String
    var payout: String
    var profit: String
}

struct GamePlinkoView: View {
    @StateObject var gamePlinkoModel =  GamePlinkoViewModel()
    @StateObject var gameModel = GameData()
    @Environment(\.presentationMode) var presentationMode
    @State var showAlert = false
    
    var body: some View {
        ZStack {
            Image(UserDefaultsManager().getSelectedBackgroundName())
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                switch gamePlinkoModel.currentIndex {
                case 0:
                    VStack {
                        HStack {
                            Button(action: {
                                presentationMode.wrappedValue.dismiss()
                               
                            }) {
                                Image(.menu)
                                    .resizable()
                                    .frame(width: 40, height: 40)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        SpriteView(scene: gamePlinkoModel.createGameScene(gameData: gameModel), options: [.allowsTransparency])
                            .ignoresSafeArea()
                            .navigationBarBackButtonHidden(true)
                        
                        Spacer()
                        
                        ZStack(alignment: .bottom) {
                            VStack {
                                HStack(spacing: UIScreen.main.bounds.width > 600 ? 75 : 15) {
                                    VStack(spacing: 0) {
                                        Text("Risk Level")
                                            .IstokWebRegular(size: 16, color: Color(red: 182/255, green: 156/255, blue: 236/266))
                                        
                                        Rectangle()
                                            .fill(.purple)
                                            .frame(width: UIScreen.main.bounds.width > 600 ? 200 : 120, height: UIScreen.main.bounds.width > 600 ? 280 : 200)
                                            .overlay {
                                                VStack(alignment: .leading) {
                                                    VStack(alignment: .leading, spacing: 10) {
                                                        HStack {
                                                            Button(action: {
                                                                gameModel.riskLevel = .high
                                                                gameModel.updateLabels(newLabels: ["x10.5", "x6.7", "x3.3", "x2", "x1", "x2", "x3.3", "x6.7", "x10.5"])
                                                            }) {
                                                                Image(gameModel.riskLevel == .high ? .selectedLevel : .unselectedLevel)
                                                                    .resizable()
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 25, height: UIScreen.main.bounds.width > 600 ? 45 : 25)
                                                                    .overlay {
                                                                        Image(.high)
                                                                            .resizable()
                                                                            .aspectRatio(contentMode: .fit)
                                                                            .frame(width: UIScreen.main.bounds.width > 600 ? 25 : 13, height: UIScreen.main.bounds.width > 600 ? 25 : 15)
                                                                    }
                                                            }
                                                            
                                                            Text("High")
                                                                .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 12)
                                                        }
                                                        
                                                        Rectangle()
                                                            .fill(.white)
                                                            .frame(height: 1)
                                                    }
                                                    
                                                    VStack(alignment: .leading, spacing: 10) {
                                                        HStack {
                                                            Button(action: {
                                                                gameModel.riskLevel = .normal
                                                                gameModel.updateLabels(newLabels: ["x8.8", "x4.2", "x2.2", "x2", "x1", "x2", "x2.2", "x4.2", "x8.8"])
                                                            }) {
                                                                Image(gameModel.riskLevel == .normal ? .selectedLevel : .unselectedLevel)
                                                                    .resizable()
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 25, height: UIScreen.main.bounds.width > 600 ? 45 : 25)
                                                                    .overlay {
                                                                        Image(.normal)
                                                                            .resizable()
                                                                            .aspectRatio(contentMode: .fit)
                                                                            .frame(width: UIScreen.main.bounds.width > 600 ? 25 : 15, height: UIScreen.main.bounds.width > 600 ? 25 : 15)
                                                                    }
                                                            }
                                                            
                                                            Text("Normal")
                                                                .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 12)
                                                        }
                                                        
                                                        Rectangle()
                                                            .fill(.white)
                                                            .frame(height: 1)
                                                    }
                                                    
                                                    HStack {
                                                        Button(action: {
                                                            gameModel.riskLevel = .low
                                                            gameModel.updateLabels(newLabels: ["x5.6", "x2.1", "x1.1", "x1", "x0.5", "x1", "x1.1", "x2.1", "x5.6"])
                                                        }) {
                                                            Image(gameModel.riskLevel == .low ? .selectedLevel : .unselectedLevel)
                                                                .resizable()
                                                                .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 25, height: UIScreen.main.bounds.width > 600 ? 45 : 25)
                                                                .overlay {
                                                                    Image(.low)
                                                                        .resizable()
                                                                        .aspectRatio(contentMode: .fit)
                                                                        .frame(width: UIScreen.main.bounds.width > 600 ? 25 : 13, height: UIScreen.main.bounds.width > 600 ? 25 : 15)
                                                                }
                                                        }
                                                        
                                                        Text("Low")
                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 12)
                                                    }
                                                    
                                                    Spacer()
                                                }
                                                .padding(.horizontal, 10)
                                                .padding(.top, 10)
                                            }
                                            .cornerRadius(10)
                                    }
                                    
                                    Button(action: {
                                        switch gameModel.betMode {
                                        case .auto:
                                            if gameModel.balance >= gameModel.bet {
                                                gameModel.playButtonTapped2()
                                            } else {
                                                showAlert = true
                                            }
                                        case .manual:
                                            if gameModel.balance >= gameModel.bet {
                                                gameModel.playButtonTapped()
                                            } else {
                                                showAlert = true
                                            }
                                        }
                                    }) {
                                        Image(.playBtn)
                                            .resizable()
                                            .frame(width: UIScreen.main.bounds.width > 600 ? 180 : UIScreen.main.bounds.width > 430 ? 150 : 115, height: UIScreen.main.bounds.width > 600 ? 180 :  UIScreen.main.bounds.width > 430 ? 150 : 115)
                                    }
                                    .offset(y: -20)
                                    
                                    VStack(spacing: 0) {
                                        Text("Bet Mode")
                                            .IstokWebRegular(size: 16, color: Color(red: 182/255, green: 156/255, blue: 236/266))
                                        
                                        Rectangle()
                                            .fill(.purple)
                                            .frame(width: UIScreen.main.bounds.width > 600 ? 200 : 120, height: UIScreen.main.bounds.width > 600 ? 280 : 200)
                                            .overlay {
                                                VStack {
                                                    VStack(alignment: .leading, spacing: 10) {
                                                        HStack {
                                                            Button(action: {
                                                                gameModel.betMode = .manual
                                                            }) {
                                                                Image(gameModel.betMode == .manual ? .selectedLevel : .unselectedLevel)
                                                                    .resizable()
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 25, height: UIScreen.main.bounds.width > 600 ? 45 : 25)
                                                                    .overlay {
                                                                        Text("M")
                                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 24 : 18)
                                                                    }
                                                            }
                                                            
                                                            Text("Manual")
                                                                .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 12)
                                                        }
                                                        
                                                        Rectangle()
                                                            .fill(.white)
                                                            .frame(height: 1)
                                                    }
                                                    
                                                    VStack(alignment: .leading, spacing: 10) {
                                                        HStack {
                                                            Button(action: {
                                                                gameModel.betMode = .auto
                                                            }) {
                                                                Image(gameModel.betMode == .auto ? .selectedLevel : .unselectedLevel)
                                                                    .resizable()
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 25, height: UIScreen.main.bounds.width > 600 ? 45 : 25)
                                                                    .overlay {
                                                                        Text("A")
                                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 24 : 18)
                                                                    }
                                                            }
                                                            
                                                            Text("Auto")
                                                                .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 12)
                                                            
                                                            Spacer()
                                                        }
                                                    }
                                                    
                                                    VStack(spacing: 0) {
                                                        Text("Number of bets")
                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 16 : 11)
                                                        
                                                        HStack {
                                                            Button(action: {
                                                                gameModel.numberOfBets -= 1
                                                            }) {
                                                                Rectangle()
                                                                    .fill(Color(red: 117/255, green: 85/255, blue: 182/255))
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 30, height: UIScreen.main.bounds.width > 600 ? 35 : 25)
                                                                    .overlay {
                                                                        Text("-")
                                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 14)
                                                                    }
                                                                    .cornerRadius(3)
                                                            }
                                                            .disabled(gameModel.numberOfBets == 1)
                                                            .opacity(gameModel.numberOfBets == 1 ? 0.6 : 1)
                                                            
                                                            Rectangle()
                                                                .fill(Color(red: 60/255, green: 21/255, blue: 110/255))
                                                                .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 30, height: UIScreen.main.bounds.width > 600 ? 35 : 25)
                                                                .overlay {
                                                                    Text("\(gameModel.numberOfBets)")
                                                                        .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 14)
                                                                }
                                                                .cornerRadius(3)
                                                            
                                                            Button(action: {
                                                                gameModel.numberOfBets += 1
                                                            }) {
                                                                Rectangle()
                                                                    .fill(Color(red: 133/255, green: 107/255, blue: 197/255))
                                                                    .frame(width: UIScreen.main.bounds.width > 600 ? 45 : 30, height: UIScreen.main.bounds.width > 600 ? 35 : 25)
                                                                    .overlay {
                                                                        Text("+")
                                                                            .IstokWebBold(size: UIScreen.main.bounds.width > 600 ? 18 : 14)
                                                                    }
                                                                    .cornerRadius(3)
                                                            }
                                                            .disabled(gameModel.numberOfBets == 10)
                                                            .opacity(gameModel.numberOfBets == 10 ? 0.6 : 1)
                                                        }
                                                    }
                                                    .disabled(gameModel.betMode == .manual)
                                                    .opacity(gameModel.betMode == .manual ? 0.6 : 1)
                                                    
                                                    Spacer()
                                                }
                                                .padding(.horizontal, 10)
                                                .padding(.top, 10)
                                            }
                                            .cornerRadius(10)
                                    }
                                }
                            }
                            
                            Image(.curveVector)
                                .resizable()
                                .frame(height: 70)
                                .overlay {
                                    VStack {
                                        Spacer()
                                        
                                        HStack {
                                            HStack(alignment: .bottom) {
                                                Button(action: {
                                                    gameModel.bet = 1
                                                }) {
                                                    Rectangle()
                                                        .fill(Color(red: 117/255, green: 85/255, blue: 182/255))
                                                        .frame(width: 60, height: 35)
                                                        .overlay {
                                                            Text("Min")
                                                                .IstokWebBold(size: 14)
                                                        }
                                                        .cornerRadius(3)
                                                }
                                                .disabled(gameModel.bet == 1)
                                                .opacity(gameModel.bet == 1 ? 0.5 : 1)
                                                
                                                Button(action: {
                                                    gameModel.bet -= 1
                                                }) {
                                                    Rectangle()
                                                        .fill(Color(red: 117/255, green: 85/255, blue: 182/255))
                                                        .frame(width: 60, height: 35)
                                                        .overlay {
                                                            Text("-")
                                                                .IstokWebBold(size: 14)
                                                        }
                                                        .cornerRadius(3)
                                                }
                                                .disabled(gameModel.bet <= 1)
                                                .opacity(gameModel.bet <= 1 ? 0.5 : 1)
                                            }
                                            .padding(.bottom, 10)
                                            
                                            Spacer()
                                            
                                            Text("Bet \(gameModel.formattedBet) FUN")
                                                .IstokWebBold(size: 12)
                                            
                                            Spacer()
                                            
                                            HStack(alignment: .bottom) {
                                                Button(action: {
                                                    gameModel.bet += 1
                                                }) {
                                                    Rectangle()
                                                        .fill(Color(red: 133/255, green: 107/255, blue: 197/255))
                                                        .frame(width: 60, height: 35)
                                                        .overlay {
                                                            Text("+")
                                                                .IstokWebBold(size: 14)
                                                        }
                                                        .cornerRadius(3)
                                                }
                                                .disabled(gameModel.bet == gameModel.balance)
                                                .opacity(gameModel.bet == gameModel.balance ? 0.5 : 1)
                                                
                                                Button(action: {
                                                    switch gameModel.betMode {
                                                    case .auto:
                                                        gameModel.bet = gameModel.balance / gameModel.numberOfBets
                                                    case .manual:
                                                        gameModel.bet = gameModel.balance
                                                    }
                                              
                                                }) {
                                                    Rectangle()
                                                        .fill(Color(red: 133/255, green: 107/255, blue: 197/255))
                                                        .frame(width: 60, height: 35)
                                                        .overlay {
                                                            Text("Max")
                                                                .IstokWebBold(size: 14)
                                                        }
                                                        .cornerRadius(3)
                                                }
                                                .disabled(gameModel.bet == gameModel.balance)
                                                .opacity(gameModel.bet == gameModel.balance ? 0.5 : 1)
                                            }
                                            .padding(.bottom, 10)
                                        }
                                        .padding(.horizontal, 10)
                                    }
                                }
                                .padding(.horizontal, UIScreen.main.bounds.width > 900 ? 150 : UIScreen.main.bounds.width > 600 ? 50 : 10)
                        }
                        
                        Text("Balance \(gameModel.formattedBalance) FUN")
                            .IstokWebRegular(size: 16, color: Color(red: 117/255, green: 85/255, blue: 182/255))
                            .padding(.bottom)
                    }
                case 1:
                    PlinkoView()
                default:
                    PlinkoView()
                }
                
                HStack(spacing: 15) {
                    VStack(spacing: 0) {
                        Text("Game")
                            .IstokWebRegular(size: 16, color: gamePlinkoModel.currentIndex == 1 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                        
                        Rectangle()
                            .fill(gamePlinkoModel.currentIndex == 1 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                            .frame(width: UIScreen.main.bounds.width * 0.28, height: 8)
                            .cornerRadius(20)
                    }
                    
                    VStack(spacing: 0) {
                        Text("Chart")
                            .IstokWebRegular(size: 16, color: gamePlinkoModel.currentIndex == 0 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                        
                        Rectangle()
                            .fill(gamePlinkoModel.currentIndex == 0 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                            .frame(width: UIScreen.main.bounds.width * 0.28, height: 8)
                            .cornerRadius(20)
                    }
                }
            }
        }
        .alert("Not enough money", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You don't have enough coins to play! Come back later.")
        }
        .gesture(
            DragGesture()
                .onEnded { gesture in
                    if gesture.translation.width > 50 {
                        withAnimation {
                            gamePlinkoModel.currentIndex = 0
                        }
                    } else if gesture.translation.width < -50 {
                        withAnimation {
                            gamePlinkoModel.currentIndex = 1
                        }
                    }
                }
        )
    }
}

#Preview {
    GamePlinkoView()
}

extension CGVector {
    func length() -> CGFloat {
        return sqrt(dx * dx + dy * dy)
    }
}
