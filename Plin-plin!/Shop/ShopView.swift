import SwiftUI

struct ShopView: View {
    @StateObject var shopModel =  ShopViewModel()
    let grids = [GridItem(.flexible(minimum: 0, maximum: 105)), GridItem(.flexible(minimum: 0, maximum: 105)), GridItem(.flexible(minimum: 0, maximum: 105))]
    @Environment(\.presentationMode) var presentationMode
    @State var showAlert = false
    
    var body: some View {
        ZStack {
            Image(UserDefaultsManager().getSelectedBackgroundName())
                .resizable()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: UIScreen.main.bounds.width > 600 ? 35 : UIScreen.main.bounds.width > 430 ? 35 : 15) {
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
                            
                            Button(action: {
                                for i in shopModel.bg.indices {
                                    shopModel.bg[i].isSelected = false
                                }
                                
                                withAnimation {
                                    shopModel.bg[0].isSelected = true
                                    shopModel.saveBgState()
                                    shopModel.ud.setSelectedBackgroundName("bg1")
                                }
                            }) {
                                Image(.default)
                                    .resizable()
                                    .frame(width: 40, height: 40)
                            }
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
                                            .frame(width: min(CGFloat(shopModel.energy), 30) / 30 * 110, height: 25)
                                            .cornerRadius(shopModel.energy == 30 ? 20 : 0)
                                    }
                                    
                                    Text("\(shopModel.energy)/30")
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
                                        Text(shopModel.formattedCoins)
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
                    
                    VStack(spacing: UIScreen.main.bounds.width > 600 ? 45 : 15) {
                        Image(.shopLabel)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 180, height: 45)
                        
                        LazyVGrid(columns: grids, spacing: 5) {
                            ForEach(0..<shopModel.bg.count, id: \.self) { index in
                                if shopModel.bg[index].isLocked {
                                    Image(.lockedBg)
                                        .resizable()
                                        .frame(width: 110, height: 110)
                                } else {
                                    Button(action: {
                                        for i in shopModel.bg.indices {
                                            shopModel.bg[i].isSelected = false
                                        }
                                        
                                        withAnimation {
                                            shopModel.bg[index].isSelected = true
                                            shopModel.saveBgState()
                                            shopModel.ud.setSelectedBackgroundName(shopModel.bg[index].name)
                                        }
                                        NotificationCenter.default.post(name: Notification.Name("UserResourcesUpdated"), object: nil)
                                    }) {
                                        ZStack {
                                            Image(.lockedBg)
                                                .resizable()
                                                .frame(width: 110, height: 110)
                                            
                                            if shopModel.bg[index].isSelected {
                                                Image(shopModel.bg[index].name)
                                                    .resizable()
                                                    .frame(width: 95, height: 95)
                                                    .cornerRadius(20)
                                                    .overlay {
                                                        RoundedRectangle(cornerRadius: 20)
                                                            .stroke(.white, lineWidth: 2)
                                                    }
                                                    .offset(x: -2.5, y: -2.5)
                                            } else {
                                                Image(shopModel.bg[index].name)
                                                    .resizable()
                                                    .frame(width: 95, height: 95)
                                                    .cornerRadius(20)
                                                    .offset(x: -2, y: -2.5)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .frame(width: 140, height: 25)
                                .opacity(0.3)
                                .cornerRadius(20)
                                .overlay {
                                    Text("10.000")
                                        .IstokWebBold(size: 15)
                                        .padding(.leading, 10)
                                        .offset(y: 1)
                                }
                            
                            Image(.coin)
                                .resizable()
                                .frame(width: 30, height: 30)
                        }
                        
                        Button(action: {
                            withAnimation {
                                if shopModel.ud.getCoins() >= 10000 {
                                    shopModel.openRandomLockedBackground()
                                    shopModel.ud.minusCoins(10000)
                                } else {
                                    showAlert = true
                                }
                            }
                        }) {
                            Image(.spin)
                                .resizable()
                                .frame(width: 120, height: 120)
                        }
                    }
                }
            }
//            .scrollDisabled(UIScreen.main.bounds.width > 370)
        }
        .alert("Not enough money", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You don't have enough coins to get image! Come back later.")
        }
    }
}

#Preview {
    ShopView()
}

