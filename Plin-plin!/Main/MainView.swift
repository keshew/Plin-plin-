import SwiftUI

struct MainView: View {
    @StateObject var mainModel =  MainViewModel()
    @State var isShop = false
    @State var isDaily = false
    @State var game1 = false
    @State var game2 = false
    @State private var showEnergyAlert = false
    @State private var showCoinAlert = false
    
    var body: some View {
        ZStack {
            Image(mainModel.bg)
                .resizable()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: UIScreen.main.bounds.width > 900 ? 100 : UIScreen.main.bounds.width > 770 ? 60 : UIScreen.main.bounds.width > 430 ? 45 : 25) {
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
                                        .frame(width: min(CGFloat(mainModel.energy), 30) / 30 * 110, height: 25)
                                        .cornerRadius(mainModel.energy >= 30 ? 20 : 0)
                                }
                                
                                Text("\(mainModel.energy)/30")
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
                                    Text(mainModel.formattedCoins)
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
                    
                    Image(mainModel.currentIndex == 1 ? .game1 : .game2)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.width > 600 ? 170 : 130)
                    
                    Image(mainModel.currentIndex == 1 ? .game1Preview : .game2Preview)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.width > 600 ? 420 : 320)
                    
                    HStack(alignment: .bottom) {
                        Button(action: {
                            isShop = true
                        }) {
                            Image(.shop)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: UIScreen.main.bounds.width > 600 ? 90 : 60, height: UIScreen.main.bounds.width > 600 ? 120 : 90)
                        }
                        
                        Spacer()
                        
                        ZStack {
                            Button(action: {
                                switch mainModel.currentIndex {
                                case 0:
                                    if mainModel.ud.getCoins() > 0 {
                                        game1 = true
                                    } else {
                                        showCoinAlert = true
                                    }
                                case 1:
                                    if mainModel.ud.getEnergy() >= 10 {
                                        game2 = true
                                        mainModel.ud.minusEnergy(10)
                                    } else {
                                        showEnergyAlert = true
                                    }
                                default:
                                    game1 = true
                                }
                            }) {
                                Image(.playBtn)
                                    .resizable()
                                    .frame(width: UIScreen.main.bounds.width > 600 ? 180 : 140, height: UIScreen.main.bounds.width > 600 ? 180 : 140)
                            }
                            .offset(y: 15)
                            
                            HStack {
                                Image(.energy)
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                
                                Text("-10")
                                    .IstokWebBold(size: 18)
                            }
                            .offset(y:  UIScreen.main.bounds.width > 600 ? -90 : -65)
                            .opacity(mainModel.currentIndex == 0 ? 0 : 1)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            isDaily = true
                        }) {
                            Image(.daily)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: UIScreen.main.bounds.width > 600 ? 90 : 60, height: UIScreen.main.bounds.width > 600 ? 120 : 90)
                        }
                    }
                    .padding(.horizontal, UIScreen.main.bounds.width > 900 ? 180 : UIScreen.main.bounds.width > 600 ? 120 : 30)
                    
                    Spacer()
                    
                    HStack(spacing: 15) {
                        Rectangle()
                            .fill(mainModel.currentIndex == 1 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                            .frame(width: UIScreen.main.bounds.width * 0.28, height: 8)
                            .cornerRadius(20)
                        
                        Rectangle()
                            .fill(mainModel.currentIndex == 0 ? Color(red: 78/255, green: 60/255, blue: 140/255) : Color(red: 182/255, green: 156/255, blue: 236/255))
                            .frame(width: UIScreen.main.bounds.width * 0.28, height: 8)
                            .cornerRadius(20)
                    }
                }
            }
//            .scrollDisabled(UIScreen.main.bounds.width > 370)
        }
        .onAppear {
            mainModel.coins = UserDefaultsManager.shared.getCoins()
            mainModel.energy = UserDefaultsManager.shared.getEnergy()
        }
        .gesture(
            DragGesture()
                .onEnded { gesture in
                    if gesture.translation.width > 50 {
                        withAnimation {
                            mainModel.currentIndex = 0
                        }
                    } else if gesture.translation.width < -50 {
                        withAnimation {
                            mainModel.currentIndex = 1
                        }
                    }
                }
        )
        .alert("Not enough energy", isPresented: $showEnergyAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You don't have enough energy to play this game! Come back later.")
        }
        .alert("Not enough coins", isPresented: $showCoinAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You don't have enough coins to play this game! Come back later.")
        }
        .fullScreenCover(isPresented: $isShop) {
            ShopView()
        }
        .fullScreenCover(isPresented: $isDaily) {
            DailyRewardsView()
        }
        .fullScreenCover(isPresented: $game1) {
            GamePlinkoView()
        }
        .fullScreenCover(isPresented: $game2) {
            SortingView()
        }
    }
}

#Preview {
    MainView()
}

extension Text {
    func IstokWebBold(size: CGFloat,
              color: Color = .white)  -> some View {
        self.font(.custom("IstokWeb-Bold", size: size))
            .foregroundColor(color)
    }
    
    func IstokWebRegular(size: CGFloat,
               color: Color = .white)  -> some View {
        self.font(.custom("IstokWeb-Regular", size: size))
            .foregroundColor(color)
    }
    
    func Modak(size: CGFloat,
               color: Color = .white)  -> some View {
        self.font(.custom("Modak-Regular", size: size))
            .foregroundColor(color)
    }
}

