import SwiftUI

struct SortingView: View {
    @StateObject var sortingModel =  SortingViewModel()
    @State var isStart = false
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            Image(UserDefaultsManager().getSelectedBackgroundName())
                .resizable()
                .ignoresSafeArea()
            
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
                    
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .frame(width: 140, height: 25)
                            .opacity(0.3)
                            .cornerRadius(20)
                            .overlay {
                                Text("\(sortingModel.coin)")
                                    .IstokWebBold(size: 15)
                                    .padding(.leading, 10)
                                    .offset(y: 1)
                            }
                        
                        Image(.coin)
                            .resizable()
                            .frame(width: 30, height: 30)
                    }
                }
                
                Spacer()
                
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 5) {
                            Text("Swipe right correctly")
                                .IstokWebRegular(size: 20)
                            
                            Image(.arrow)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .scaleEffect(x: -1)
                                .frame(width: 80, height: 20)
                        }
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Incorrect swipe left")
                                .IstokWebRegular(size: 20)
                            
                            Image(.arrow)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 80, height: 20)
                        }
                        
                        Spacer()
                    }
                }
                .padding(.horizontal, UIScreen.main.bounds.width > 600 ? 220 : 20)
                .opacity(isStart ? 0 : 1)
                
                Image(sortingModel.currentBall)
                    .resizable()
                    .frame(width: 300, height: 300)
                
                Spacer()
                
                VStack(spacing: 10) {
                    Text("TAP TO START")
                        .IstokWebRegular(size: 40)
                        .opacity(isStart ? 0 : 1)
                    HStack {
                        Image(.ball1)
                            .resizable()
                            .frame(width: 40, height: 40)
                        
                        Image(.arrow2)
                            .resizable()
                            .frame(width: 20, height: 20)
                        
                        Image(.right)
                            .resizable()
                            .frame(width: 30, height: 30)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 13)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(10)
                }
            }
            
            
            if !sortingModel.message.isEmpty {
                ZStack {
                    Color.black.opacity(0.7).ignoresSafeArea()
                    
                    if !sortingModel.message.isEmpty {
                        VStack {
                            Spacer()
                            
                            Text(sortingModel.message)
                                .IstokWebBold(size: 34, color: Color(red: 187/255, green: 25/255, blue: 36/255))
                                .transition(.opacity)
                                .animation(.easeInOut(duration: 0.5), value: sortingModel.message)
                            
                            Spacer()
                            
                            Text("Tap to start again!")
                                .IstokWebBold(size: 34)
                                .transition(.opacity)
                                .animation(.easeInOut(duration: 0.5), value: sortingModel.message)
                        }
                    }
                }
                .onTapGesture {
                    withAnimation {
                        isStart = false
                        sortingModel.currentBall = "ball_1"
                        sortingModel.message = ""
                    }
                }
            }
        }
        .onTapGesture {
            if !isStart {
                withAnimation {
                    isStart.toggle()
                    sortingModel.nextBall()
                    sortingModel.message = ""
                }
            }
        }
        .gesture(
            DragGesture(minimumDistance: 50)
                .onEnded { value in
                    if abs(value.translation.width) > abs(value.translation.height) {
                        if value.translation.width > 0 {
                            if isStart {
                                sortingModel.swipe(direction: .right)
                            }
                        } else {
                            if isStart {
                                sortingModel.swipe(direction: .left)
                            }
                        }
                    }
                }
        )
    }
}

#Preview {
    SortingView()
}

