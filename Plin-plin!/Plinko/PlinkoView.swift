import SwiftUI

struct PlinkoView: View {
    @StateObject var plinkoModel =  PlinkoViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            VStack(spacing: 15) {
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
                
                VStack {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Time")
                                .IstokWebBold(size: 16)
                            
                            Spacer()
                            
                            Text("Bet")
                                .IstokWebBold(size: 16)
                            
                            Spacer()
                            
                            Text("Payout")
                                .IstokWebBold(size: 16)
                            
                            Spacer()
                            
                            Text("Profit")
                                .IstokWebBold(size: 16)
                        }
                        .padding(.horizontal, 10)
                        
                        Rectangle()
                            .fill(.white)
                            .frame(height: 1)
                    }
                    ScrollView(showsIndicators: false) {
                        ForEach(plinkoModel.charts.indices.reversed(), id: \.self) { index in
                            HStack {
                                Text(plinkoModel.charts[index].time)
                                    .IstokWebRegular(size: 14)

                                Spacer()

                                Text("\(plinkoModel.charts[index].bet) FUN")
                                    .IstokWebRegular(size: 14)

                                Spacer()

                                Text(plinkoModel.charts[index].payout)
                                    .IstokWebRegular(size: 14)
                                    .padding(.leading)
                                    .frame(width: 50)
                                
                                Spacer()

                                Rectangle()
                                    .fill(plinkoModel.charts[index].profit.hasPrefix("+") ? Color(red: 249/255, green: 154/255, blue: 28/255) : Color(red: 39/255, green: 146/255, blue: 175/255))
                                    .frame(width: 85, height: 15)
                                    .overlay {
                                        Text(plinkoModel.charts[index].profit)
                                            .IstokWebRegular(size: 10)
                                    }
                            }
                        }

                    }
                }
                .padding(.horizontal)
            }
        }
        .onAppear {
            plinkoModel.loadChartData()
        }
    }
}

#Preview {
    PlinkoView()
}

