import SwiftUI

struct SplashLogoView: View {
    @State private var scale = 0.1
    @State private var opacity = 0.0

    @ObservedObject var coordinator: AppCoordinator

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("SplashBackground")
                    .ignoresSafeArea()

                Image("SplashLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: min(
                            geometry.size.width * 0.72,
                            geometry.size.height * 0.9
                        )
                    )
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height / 2
                    )
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeIn(duration: 1.5)) {
                scale = 1.0
                opacity = 1.0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                coordinator.switchToMain()
            }
        }
    }
}
#Preview("Splash") {
    SplashLogoView(
        coordinator: AppCoordinator()
    )
}
