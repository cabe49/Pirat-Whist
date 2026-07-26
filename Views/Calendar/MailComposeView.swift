import SwiftUI
import MessageUI

struct MailAttachment: Identifiable {
    let id = UUID()

    let data: Data
    let mimeType: String
    let fileName: String
}

struct MailComposeView: UIViewControllerRepresentable {
    let recipients: [String]
    let subject: String
    let body: String
    let isHTML: Bool
    let attachments: [MailAttachment]

    let onFinished: (MFMailComposeResult, Error?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinished: onFinished)
    }

    func makeUIViewController(
        context: Context
    ) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()

        controller.mailComposeDelegate = context.coordinator
        controller.setToRecipients(recipients)
        controller.setSubject(subject)
        controller.setMessageBody(body, isHTML: isHTML)

        for attachment in attachments {
            controller.addAttachmentData(
                attachment.data,
                mimeType: attachment.mimeType,
                fileName: attachment.fileName
            )
        }

        return controller
    }

    func updateUIViewController(
        _ uiViewController: MFMailComposeViewController,
        context: Context
    ) {
    }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        private let onFinished: (MFMailComposeResult, Error?) -> Void

        init(
            onFinished: @escaping (MFMailComposeResult, Error?) -> Void
        ) {
            self.onFinished = onFinished
        }

        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            onFinished(result, error)
        }
    }
}
