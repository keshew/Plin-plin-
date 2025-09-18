import SwiftUI

struct Reward: Codable {
    var item: Item
    var count: Count
    var isGot: Bool = false
    var isInfinityTime: Bool = false
}

enum Item: Codable {
    case coin
    case energy
}

enum Count: Int, Codable {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case ten = 10
    case eleven = 11
    case twelve = 12
    case thirteen = 13
    case fifteen = 15
    case twenty = 20
    case twentyOne = 21
    case twentyTwo = 22
    case twentyThree = 23
    case twentyFourth = 24
    case twentyFive = 25
    case fifty = 50
    case fiftyFive = 55
    case sixty = 60
    case sixtyFive = 65
    case seventy = 70
    case oneHundredForty = 140
    case oneHundredFortyFive = 145
    case oneHundredFifty = 150
    case oneHundredFiftyFive = 155
    case oneHundredSixty = 160
    case threeHundredTwenty = 320
    case fortyEight = 48
    case threeHundredTwentyFive = 325
    case fortyNine = 49
}


struct DailyRewardsView: View {
    @StateObject var dailyRewardModel =  DailyRewardsViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    let grids = [GridItem(.flexible(minimum: 0, maximum: 55)),
                 GridItem(.flexible(minimum: 0, maximum: 55)),
                 GridItem(.flexible(minimum: 0, maximum: 55)),
                 GridItem(.flexible(minimum: 0, maximum: 55))]
    
    var body: some View {
        ZStack {
            Image(UserDefaultsManager().getSelectedBackgroundName())
                .resizable()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 15) {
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
                        
                        HStack {
                            ZStack(alignment: .leading) {
                                ZStack {
                                    ZStack(alignment: .leading) {
                                        Rectangle()
                                            .fill(.black.opacity(0.9))
                                            .frame(width: 110, height: 25)
                                            .opacity(0.3)
                                            .cornerRadius(20)
                                        
                                        Rectangle()
                                            .fill(LinearGradient(colors: [Color(red: 215/255, green: 77/255, blue: 171/255),
                                                                          Color(red: 223/255, green: 21/255, blue: 122/255)], startPoint: .leading, endPoint: .trailing))
                                            .frame(width: min(CGFloat(dailyRewardModel.energy), 30) / 30 * 110, height: 25)
                                            .cornerRadius(dailyRewardModel.energy >= 30 ? 20 : 0)
                                    }
                                    
                                    Text("\(dailyRewardModel.energy)/30")
                                        .IstokWebBold(size: 15)
                                }
                                
                                Image(.energy)
                                    .resizable()
                                    .frame(width: 30, height: 30)
                                    .offset(x: -10)
                            }
                            
                            Spacer()
                            
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .frame(width: 110, height: 25)
                                    .opacity(0.3)
                                    .cornerRadius(20)
                                    .overlay {
                                        Text(dailyRewardModel.formattedCoins)
                                            .IstokWebBold(size: 12)
                                            .padding(.leading, 13)
                                            .offset(x: 2, y: 1)
                                    }
                                
                                Image(.coin)
                                    .resizable()
                                    .frame(width: 30, height: 30)
                            }
                        }
                        .padding(.horizontal, 70)
                    }
                    
                    Image(.rewardLabel)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 230, height: 85)
                    
                    ZStack {
                        Image(.bgReward1)
                            .resizable()
                            .frame(width: 310, height: 540)
                            .offset(x: 5, y: 5)
                        
                        Image(.bgReward2)
                            .resizable()
                            .frame(width: 280, height: 515)
                        
                        LazyVGrid(columns: grids, spacing: 0) {
                            ForEach(0..<32, id: \.self) { index in
                                if dailyRewardModel.rewards[index].isGot {
                                        ZStack {
                                            Image(.itemBack)
                                                .resizable()
                                                .frame(width: 60, height: 60)
                                            
                                            VStack(spacing: 3) {
                                                ZStack(alignment: .bottomTrailing) {
                                                    Image("\(dailyRewardModel.rewards[index].item)")
                                                        .resizable()
                                                        .frame(width: dailyRewardModel.rewards[index].item == .energy ? 30 : 30, height: 30)
                                                    
                                                    Image(.got)
                                                        .resizable()
                                                        .frame(width: 20, height: 20)
                                                        .offset(x: 5, y: 5)
                                                }
                                                
                                                Text("+\(dailyRewardModel.rewards[index].count.rawValue)")
                                                    .IstokWebBold(size: 13)
                                                    .outlineText(color: Color(red: 203/255, green: 80/255, blue: 1/255), width: 0.8)
                                            }
                                            .offset(y: 3)
                                        }
                                } else if dailyRewardModel.canClaimReward(at: index) {
                                    Button(action: {
                                        dailyRewardModel.getReward(at: index)
                                        dailyRewardModel.energy = UserDefaultsManager.shared.getEnergy()
                                        dailyRewardModel.coins = UserDefaultsManager.shared.getCoins()
                                    }) {
                                        ZStack {
                                            Image(.itemBack)
                                                .resizable()
                                                .frame(width: 60, height: 60)
                                            
                                            VStack(spacing: 3) {
                                                ZStack(alignment: .bottomTrailing) {
                                                    Image("\(dailyRewardModel.rewards[index].item)")
                                                        .resizable()
                                                        .frame(width: dailyRewardModel.rewards[index].item == .energy ? 30 : 30, height: 30)
                                                }
                                                
                                                Text("+\(dailyRewardModel.rewards[index].count.rawValue)")
                                                    .IstokWebBold(size: 13)
                                                    .outlineText(color: Color(red: 203/255, green: 80/255, blue: 1/255), width: 0.8)
                                            }
                                        }
                                    }
                                } else {
                                    ZStack {
                                        Image(.itemBack2)
                                            .resizable()
                                            .frame(width: 60, height: 60)
                                        
                                        VStack(spacing: 3) {
                                            Image("\(dailyRewardModel.rewards[index].item)")
                                                .resizable()
                                                .frame(width: dailyRewardModel.rewards[index].item == .energy ? 30 : 30, height: 30)
                                            
                                            Text("+\(dailyRewardModel.rewards[index].count.rawValue)")
                                                .IstokWebBold(size: 13)
                                                .outlineText(color: Color(red: 135/255, green: 135/255, blue: 135/255), width: 0.8)
                                        }
                                        .offset(y: 3)
                                    }
                                }
                            }
                        }
                    }
                    
                    Button(action: {
                        dailyRewardModel.claimAllAvailableRewards()
                        dailyRewardModel.energy = UserDefaultsManager.shared.getEnergy()
                        dailyRewardModel.coins = UserDefaultsManager.shared.getCoins()
                    }) {
                        Image(.takeAll)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 120, height: 40)
                    }
                }
            }
        }
    }
}

#Preview {
    DailyRewardsView()
}

extension View {
    func outlineText(color: Color, width: CGFloat) -> some View {
        modifier(StrokeModifier(strokeSize: width, strokeColor: color))
    }
}

struct StrokeModifier: ViewModifier {
    private let id = UUID()
    var strokeSize: CGFloat = 1
    var strokeColor: Color = .blue
    
    func body(content: Content) -> some View {
        content
            .padding(strokeSize*2)
            .background (Rectangle()
                .foregroundStyle(strokeColor)
                .mask({
                    outline(context: content)
                })
            )}
    
    func outline(context:Content) -> some View {
        Canvas { context, size in
            context.addFilter(.alphaThreshold(min: 0.01))
            context.drawLayer { layer in
                if let text = context.resolveSymbol(id: id) {
                    layer.draw(text, at: .init(x: size.width/2, y: size.height/2))
                }
            }
        } symbols: {
            context.tag(id)
                .blur(radius: strokeSize)
        }
    }
}
