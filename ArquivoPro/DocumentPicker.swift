import SwiftUI
import UniformTypeIdentifiers

struct DocumentPicker: UIViewControllerRepresentable {
    let onPick: ([URL]) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController { let c = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true); c.allowsMultipleSelection = true; c.delegate = context.coordinator; return c }
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    final class Coordinator: NSObject, UIDocumentPickerDelegate { let onPick: ([URL]) -> Void; init(onPick: @escaping ([URL]) -> Void) { self.onPick = onPick }; func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) { onPick(urls) } }
}
