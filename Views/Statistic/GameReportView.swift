import SwiftUI
import SwiftData
import MessageUI

struct GameReportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var settings = AppSettings.shared
    @Query(sort: \Player.name) private var players: [Player]
    @State private var pendingNewGame: Game?
    @State private var showingNextGameSheet = false
    @State private var shouldShowMailAfterNextGame = false
    @State private var mailAttachment: MailAttachment?
    @State private var mailFlowShouldFinish = false
    @State private var resultSheet: ResultSheetState?

    let game: Game

    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    var onFinishedFlow: () -> Void = {}
    
    var body: some View {
        List {
            GameSummaryStatisticsView(
                game: game)
        }
        .navigationTitle("Kamp rapport")
        .toolbar {
            LogoToolbarItem()
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.backward")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(
                    systemImage: "calendar.badge.plus",
                    accessibilityLabel: "Opret næste spil"
                ) {
                    showingNextGameSheet = true
                }
            }
        }
        
        .sheet(
            isPresented: $showingNextGameSheet,
            onDismiss: presentMailAfterNextGameIfNeeded
        ) {
            NavigationStack {
                NextGameEventView(
                    game: game,
                    players: players,
                    selectedGame: $selectedGame,
                    selectedRound: $selectedRound,
                    selectedTab: $selectedTab
                ) { newGame in
                    pendingNewGame = newGame
                    shouldShowMailAfterNextGame = true
                }
            }
        }
        
        .sheet(
            item: $mailAttachment,
            onDismiss: {
                guard mailFlowShouldFinish else { return }

                mailFlowShouldFinish = false
                finishFlow()
            }
        ) { attachment in
            MailComposeView(
                recipients: recipientEmails,
                subject: mailSubject,
                body: mailBody,
                isHTML: false,
                attachments: [attachment],
                onFinished: { result, error in
                    if let error {
                        resultSheet = .error(
                            title: "Mail kunne ikke sendes",
                            message: error.localizedDescription
                        )
                    } else {
                        switch result {
                        case .sent, .saved:
                            mailFlowShouldFinish = true

                        case .cancelled:
                            mailFlowShouldFinish = false

                        case .failed:
                            resultSheet = .error(
                                title: "Mail kunne ikke sendes",
                                message: ""
                            )

                        @unknown default:
                            mailFlowShouldFinish = false
                        }
                    }

                    mailAttachment = nil
                }
            )
        }
        .sheet(item: $resultSheet) { state in
            ResultSheet(state: state) {
                resultSheet = nil
            }
        }
    }
    
    private var recipientEmails: [String] {
        game.players
            .compactMap { $0 }
            .compactMap(\.emailAddress)
    }

    private var mailSubject: String {
        String(localized: """
        Piratwhist - spil data
        """,
     comment: "Mail subject sent together with an exported PiratWhist backup")
    }

    
    private var mailBody: String {
        String(localized: """
        Kære medspiller

        Vedhæftet finder du PiratWhist-oplysninger fra vores spil.

        Du kan importere dem i PiratWhist-appen:

        1. Tryk på den vedhæftede fil.
        2. Vælg PiratWhist.
        3. Følg vejledningen i appen.
        4. Dine spil, runder og statistikker er nu opdaterede.

        God fornøjelse!

        Venlig hilsen
        PiratWhist-teamet
        """,
        comment: "Mail body sent together with an exported PiratWhist backup")
    }

    @MainActor
    private func presentMailAfterNextGameIfNeeded() {
        guard shouldShowMailAfterNextGame else { return }

        shouldShowMailAfterNextGame = false
        prepareBackupMail()
    }
    
    @MainActor
    private func prepareBackupMail() {
        guard mailAttachment == nil else { return }
        
        guard !recipientEmails.isEmpty else {
            resultSheet = .error(
                title: String(localized: "Mail fejl"),
                message: String(localized: "Ingen af spillerne i spillet har en mailadresse.")
            )
            return
        }

        guard MFMailComposeViewController.canSendMail() else {
            resultSheet = .error(
                title: String(localized: "Mail fejl"),
                message: String(localized: """
                    Ingen af spillerne i spillet har en mailadresse.
                    Mail med spildata kan derfor ikke sendes.
                """)
            )
            return
        }

        do {
            let backupURL = try exportJSONBackup(
                modelContext: modelContext
            )

            let data = try Data(contentsOf: backupURL)

            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd_HH-mm"

            mailAttachment = MailAttachment(
                data: data,
                mimeType: "application/vnd.piratwhist.backup+json",
                fileName:
                    "PiratWhist_Backup_\(formatter.string(from: .now)).piratwhist"
            )

        } catch {
            resultSheet = .error(
                title: String(localized: "Backup dannelse"),
                message: String(localized: " Fejl backup: \(error.localizedDescription)")
            )
        }
    }
    
    @MainActor
    private func finishFlow() {
        if let pendingNewGame {
            selectedGame = pendingNewGame
        }

        selectedRound = nil
        selectedTab = .games

        pendingNewGame = nil

        onFinishedFlow()
    }
    
}

#Preview("Game Report") {
    @Previewable @State var selectedGame: Game? = PreviewData.game1
    @Previewable @State var selectedRound: Round? = nil
    @Previewable @State var selectedTab: MainTab = .statistics

    NavigationStack {
        GameReportView(
            game: PreviewData.game1,
            selectedGame: $selectedGame,
            selectedRound: $selectedRound,
            selectedTab: $selectedTab
        )
    }
    .modelContainer(PreviewData.container)
}
