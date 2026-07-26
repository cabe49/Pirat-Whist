import SwiftUI

struct LogoToolbarItem: ToolbarContent {
    var imageName: String = AppSettings.logoImageName
    var height: CGFloat = AppSettings.toolbarLogoHeight

    var body: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(height: height)
                .accessibilityHidden(true)
        }
    }
}
