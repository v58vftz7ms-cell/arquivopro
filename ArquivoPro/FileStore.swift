import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor final class FileStore: ObservableObject {
    @Published private(set) var files: [FileItem] = []
    @Published var favorites: Set<URL> = []
    @Published var recents: [URL] = []
    let root: URL
    private let fm = FileManager.default
    init() {
        root = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
        favorites = Set((UserDefaults.standard.array(forKey: "favorites") as? [String] ?? []).compactMap(URL.init(string:)))
        recents = (UserDefaults.standard.array(forKey: "recents") as? [String] ?? []).compactMap(URL.init(string:))
        reload()
    }
    func reload() { files = scan(root) }
    func scan(_ url: URL) -> [FileItem] {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey, .contentTypeKey]
        guard let urls = try? fm.contentsOfDirectory(at: url, includingPropertiesForKeys: Array(keys), options: [.skipsHiddenFiles]) else { return [] }
        return urls.compactMap { u in
            let v = try? u.resourceValues(forKeys: keys)
            return FileItem(id: u, url: u, name: u.lastPathComponent, size: Int64(v?.fileSize ?? 0), modified: v?.contentModificationDate ?? .distantPast, isDirectory: v?.isDirectory ?? false, type: v?.contentType ?? .data)
        }
    }
    func filtered(location: FileLocation, query: String, sort: FileSort) -> [FileItem] {
        var result = location == .favorites ? files.filter { favorites.contains($0.url) } : files
        if location == .recent { result = recents.compactMap { u in files.first { $0.url == u } } }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).folding(options: .diacriticInsensitive, locale: .current).lowercased()
        if !q.isEmpty { result = result.filter { $0.name.folding(options: .diacriticInsensitive, locale: .current).lowercased().contains(q) } }
        switch sort { case .recent: result.sort { $0.modified > $1.modified }; case .oldest: result.sort { $0.modified < $1.modified }; case .nameAZ: result.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }; case .nameZA: result.sort { $0.name.localizedStandardCompare($1.name) == .orderedDescending }; case .largest: result.sort { $0.size > $1.size }; case .smallest: result.sort { $0.size < $1.size } }
        return result
    }
    func toggleFavorite(_ u: URL) {
        if favorites.contains(u) {
            favorites.remove(u)
        } else {
            favorites.insert(u)
        }
        persist()
    }
    func markRecent(_ u: URL) { recents.removeAll { $0 == u }; recents.insert(u, at: 0); recents = Array(recents.prefix(50)); persist() }
    func importFiles(_ urls: [URL]) { for source in urls { var target = root.appendingPathComponent(source.lastPathComponent); var i = 1; while fm.fileExists(atPath: target.path) { target = root.appendingPathComponent("\(source.deletingPathExtension().lastPathComponent) \(i).\(source.pathExtension)"); i += 1 }; do { if source.startAccessingSecurityScopedResource() { defer { source.stopAccessingSecurityScopedResource() }; try fm.copyItem(at: source, to: target) } } catch { print(error) } }; reload() }
    func createFolder(named name: String) { let n = name.trimmingCharacters(in: .whitespacesAndNewlines); guard !n.isEmpty else { return }; try? fm.createDirectory(at: root.appendingPathComponent(n), withIntermediateDirectories: true); reload() }
    private func persist() { UserDefaults.standard.set(favorites.map(\.absoluteString), forKey: "favorites"); UserDefaults.standard.set(recents.map(\.absoluteString), forKey: "recents") }
}
