import SwiftUI

struct SplashLogoView: View {
    @State private var scale = 0.1
    @State private var opacity = 0.0
    @ObservedObject var coordinator: AppCoordinator
    
    var body: some View {
        ZStack {
            Color("SplashBackground")
                .ignoresSafeArea()
            VStack {
                Image("SplashLogo")
                    .resizable()
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .onAppear {
                        withAnimation(.easeIn(duration: 1.5)) {
                            self.scale = 0.75
                            self.opacity = 1.0
                        }
                    }
            }
            .edgesIgnoringSafeArea(.all)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    coordinator.switchToMain()
                }
            }
        }
    }
}

#Preview("Splash") {
    SplashLogoView(
        coordinator: AppCoordinator()
    )
}
