import Foundation
import UniformTypeIdentifiers

struct FileItem: Identifiable, Hashable {
    let id: URL
    let url: URL
    let name: String
    let size: Int64
    let modified: Date
    let isDirectory: Bool
    let type: UTType
    var icon: String { isDirectory ? "folder.fill" : (type.conforms(to: .image) ? "photo" : type.conforms(to: .audio) ? "waveform" : type.conforms(to: .movie) ? "film" : "doc.text") }
    var sizeLabel: String { isDirectory ? "Pasta" : ByteCountFormatter.string(fromByteCount: size, countStyle: .file) }
}

enum FileSort: String, CaseIterable, Identifiable {
    case recent = "Mais recentes", oldest = "Mais antigos", nameAZ = "Nome: A → Z", nameZA = "Nome: Z → A", largest = "Maior tamanho", smallest = "Menor tamanho"
    var id: String { rawValue }
}

enum FileLocation: String, CaseIterable, Identifiable {
    case home = "Neste iPhone", imported = "Importados", recent = "Recentes", favorites = "Favoritos"
    var id: String { rawValue }
    var icon: String { switch self { case .home: return "iphone"; case .imported: return "tray.and.arrow.down"; case .recent: return "clock"; case .favorites: return "star.fill" } }
}
