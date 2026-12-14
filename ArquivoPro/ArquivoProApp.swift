import SwiftUI

@main struct ArquivoProApp: App {
    @StateObject private var store = FileStore()
    var body: some Scene { WindowGroup { ContentView().environmentObject(store) } }
}
