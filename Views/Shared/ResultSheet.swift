import SwiftUI

struct ResultSheet: View {
    let state: ResultSheetState
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: iconName)
                .font(.system(size: 58))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(iconColor)

            VStack(spacing: 12) {
                Text(state.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(state.message)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Button(state.buttonTitle) {
                onDismiss()
            }
            .buttonStyle(.borderedProminent)
            .tint(iconColor)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private var iconName: String {
        switch state.style {
        case .success:
            return "checkmark.circle.fill"

        case .warning:
            return "exclamationmark.triangle.fill"

        case .error:
            return "xmark.octagon.fill"

        case .information:
            return "info.circle.fill"
        }
    }

    private var iconColor: Color {
        switch state.style {
        case .success:
            return .green

        case .warning:
            return .orange

        case .error:
            return .red

        case .information:
            return .blue
        }
    }
}
