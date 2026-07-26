import Foundation

struct ResultSheetState: Identifiable {
    enum Style {
        case success
        case warning
        case error
        case information
    }

    let id = UUID()
    let style: Style
    let title: String
    let message: String
    var buttonTitle: String = "OK"
}

extension ResultSheetState {

    static func error(
        title: String,
        message: String
    ) -> ResultSheetState {
        .init(
            style: .error,
            title: title,
            message: message
        )
    }

    static func error(
        title: String,
        error: Error
    ) -> ResultSheetState {
        .init(
            style: .error,
            title: title,
            message: error.localizedDescription
        )
    }

    static func success(
        title: String,
        message: String
    ) -> ResultSheetState {
        .init(
            style: .success,
            title: title,
            message: message
        )
    }

    static func information(
        title: String,
        message: String
    ) -> ResultSheetState {
        .init(
            style: .information,
            title: title,
            message: message
        )
    }

    static func warning(
        title: String,
        message: String
    ) -> ResultSheetState {
        .init(
            style: .warning,
            title: title,
            message: message
        )
    }
}
