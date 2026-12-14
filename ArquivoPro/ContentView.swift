import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: FileStore
    @State private var location: FileLocation = .home
    @State private var sort: FileSort = .recent
    @State private var query = ""
    @State private var showPicker = false
    @State private var showFolder = false
    @State private var folderName = ""
    @State private var previewURL: URL?
    @State private var shareURL: URL?
    @State private var grid = false
    private var items: [FileItem] { store.filtered(location: location, query: query, sort: sort) }
    var body: some View {
        NavigationSplitView {
            List(FileLocation.allCases, selection: $location) { item in Label(item.rawValue, systemImage: item.icon).tag(item) }
                .navigationTitle("Arquivo Pro")
        } detail: {
            NavigationStack {
                VStack(spacing: 0) {
                    HStack { Image(systemName: "magnifyingglass"); TextField("Buscar arquivos", text: $query).textFieldStyle(.plain); if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill") } } }
                        .padding(12).background(.thinMaterial).clipShape(RoundedRectangle(cornerRadius: 12)).padding(.horizontal)
                    HStack { Text("\(items.count) itens").font(.subheadline).foregroundStyle(.secondary); Spacer(); Menu { Picker("Ordenar", selection: $sort) { ForEach(FileSort.allCases) { Text($0.rawValue).tag($0) } } } label: { Label(sort.rawValue, systemImage: "arrow.up.arrow.down") }; Button { grid.toggle() } label: { Image(systemName: grid ? "list.bullet" : "square.grid.2x2") } }.padding()
                    if grid { ScrollView { LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))]) { ForEach(items) { item in FileCard(item: item, favorite: store.favorites.contains(item.url), onOpen: { open(item) }, onFavorite: { store.toggleFavorite(item.url) }) } }.padding() } }
                    else { List { ForEach(items) { item in FileRow(item: item, favorite: store.favorites.contains(item.url), onOpen: { open(item) }, onFavorite: { store.toggleFavorite(item.url) }, onShare: { shareURL = item.url }) }.onDelete { offsets in offsets.map { items[$0] }.forEach { try? FileManager.default.removeItem(at: $0.url) }; store.reload() } } }
                }
                .navigationTitle(location.rawValue)
                .toolbar { ToolbarItemGroup(placement: .topBarTrailing) { Button { showFolder = true } label: { Image(systemName: "folder.badge.plus") }; Button { showPicker = true } label: { Image(systemName: "plus") } } }
            }
        }
        .sheet(isPresented: $showPicker) { DocumentPicker { store.importFiles($0); showPicker = false } }
        .sheet(item: Binding(get: { previewURL.map(PreviewItem.init) }, set: { previewURL = $0?.url })) { p in PreviewController(url: p.url) }
        .sheet(item: Binding(get: { shareURL.map(PreviewItem.init) }, set: { shareURL = $0?.url })) { p in ActivityView(activityItems: [p.url]) }
        .alert("Nova pasta", isPresented: $showFolder) { TextField("Nome", text: $folderName); Button("Cancelar", role: .cancel) { folderName = "" }; Button("Criar") { store.createFolder(named: folderName); folderName = "" } }
    }
    private func open(_ item: FileItem) { guard !item.isDirectory else { return }; store.markRecent(item.url); previewURL = item.url }
}

struct PreviewItem: Identifiable { let url: URL; var id: URL { url } }
struct FileRow: View {
    let item: FileItem; let favorite: Bool; let onOpen: () -> Void; let onFavorite: () -> Void; let onShare: () -> Void
    var body: some View { Button(action: onOpen) { HStack { Image(systemName: item.icon).font(.title2).foregroundStyle(item.isDirectory ? .blue : .accentColor).frame(width: 34); VStack(alignment: .leading) { Text(item.name).lineLimit(1); Text("\(item.sizeLabel) • \(item.modified.formatted(date: .abbreviated, time: .shortened))").font(.caption).foregroundStyle(.secondary) }; Spacer(); Button(action: onFavorite) { Image(systemName: favorite ? "star.fill" : "star").foregroundStyle(favorite ? .yellow : .secondary) }; Menu { Button("Compartilhar", action: onShare); Button(favorite ? "Remover dos favoritos" : "Adicionar aos favoritos", action: onFavorite) } label: { Image(systemName: "ellipsis.circle") }.buttonStyle(.plain) } }.buttonStyle(.plain) }
}
struct FileCard: View {
    let item: FileItem; let favorite: Bool; let onOpen: () -> Void; let onFavorite: () -> Void
    var body: some View { Button(action: onOpen) { VStack(alignment: .leading, spacing: 8) { Image(systemName: item.icon).font(.system(size: 34)).foregroundStyle(item.isDirectory ? .blue : .accentColor); Text(item.name).font(.headline).lineLimit(2); Text(item.sizeLabel).font(.caption).foregroundStyle(.secondary); HStack { Spacer(); Button(action: onFavorite) { Image(systemName: favorite ? "star.fill" : "star") }.buttonStyle(.plain) } }.frame(maxWidth: .infinity, alignment: .leading).padding().background(.quaternary.opacity(0.35)).clipShape(RoundedRectangle(cornerRadius: 16)) }.buttonStyle(.plain) }
}
struct ActivityView: UIViewControllerRepresentable { let activityItems: [Any]; func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: activityItems, applicationActivities: nil) }; func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {} }
