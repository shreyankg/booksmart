import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            BookListView()
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}