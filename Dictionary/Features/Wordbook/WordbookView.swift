import SwiftUI

struct WordbookView: View {
    var body: some View {
        NavigationStack {
            Text("单词本")
                .navigationTitle("单词本")
        }
    }
}

#Preview {
    WordbookView()
}
