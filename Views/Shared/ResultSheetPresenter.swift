import SwiftUI

extension View {

    func resultSheet(
        _ item: Binding<ResultSheetState?>
    ) -> some View {

        sheet(item: item) { state in
            ResultSheet(state: state) {
                item.wrappedValue = nil
            }
        }
    }
}
