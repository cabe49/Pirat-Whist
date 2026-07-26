import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var settings = AppSettings.shared
    @AppStorage("appAppearance")
    private var appAppearance: AppAppearance = .system
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Spil") {
                    Toggle("Vis splash ved opstart", isOn: $settings.showSplash)
                    Toggle("Godkend sletning", isOn: $settings.confirmDeletion)

                    DatePicker(
                        "Starttid for nyt spil",
                        selection: $settings.gameStartTime,
                        displayedComponents: .hourAndMinute
                    )
                    Picker("Udseende", selection: $settings.appAppearance) {
                        Text("Følg systemet").tag(AppAppearance.system)
                        Text("Lyst").tag(AppAppearance.light)
                        Text("Mørkt").tag(AppAppearance.dark)
                    }
                }
                
                Section("Statistik") {
                    Picker(
                        "Antal placeringer",
                        selection: $settings.statisticsTopCount
                    ) {
                        ForEach(1...5, id: \.self) { count in
                            Text("\(count)").tag(count)
                        }
                    }
                    Text(
                        "Bestemmer hvor mange spillere der vises i top-lister og statistikker."
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Indstillinger")
            .toolbar {
                LogoToolbarItem()
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                }

            }
        }
    }
}

#Preview {
    SettingsView()
}
