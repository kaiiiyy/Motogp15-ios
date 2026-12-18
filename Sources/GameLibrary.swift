import Foundation
import Combine

@MainActor
final class GameLibrary: ObservableObject {
    @Published var isoURL: URL?
    @Published var message = "Pilih file ISO MotoGP 15."
    @Published var errorMessage: String?
    @Published var showingShareSheet = false

    private let bookmarkKey = "MotoGP15ISOBookmark"
    private var scopedURL: URL?

    init() {
        restoreBookmark()
    }

    func selectISO(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.pathExtension.lowercased() == "iso" else {
                errorMessage = "Pilih file dengan ekstensi .iso."
                return
            }

            if let oldURL = scopedURL {
                oldURL.stopAccessingSecurityScopedResource()
            }

            _ = url.startAccessingSecurityScopedResource()
            scopedURL = url
            isoURL = url

            do {
                let data = try url.bookmarkData(
                    options: [],
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                )
                UserDefaults.standard.set(data, forKey: bookmarkKey)
                message = "ISO dipilih. File tetap di lokasi asal."
            } catch {
                message = "ISO tersedia untuk sesi ini. Pilih ulang jika akses hilang."
            }

        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    private func restoreBookmark() {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return }

        do {
            var stale = false
            let url = try URL(
                resolvingBookmarkData: data,
                options: [],
                relativeTo: nil,
                bookmarkDataIsStale: &stale
            )
            _ = url.startAccessingSecurityScopedResource()
            scopedURL = url
            isoURL = url
            message = stale ? "Pilih ulang ISO untuk memperbarui akses." : "ISO terakhir ditemukan."
        } catch {
            message = "Akses ISO lama tidak tersedia. Pilih ulang file."
        }
    }

    var fileName: String {
        isoURL?.lastPathComponent ?? "Belum ada ISO"
    }

    var fileSize: String {
        guard let url = isoURL,
              let values = try? url.resourceValues(forKeys: [.fileSizeKey]),
              let count = values.fileSize else {
            return "Ukuran belum diketahui"
        }
        return ByteCountFormatter.string(fromByteCount: Int64(count), countStyle: .file)
    }

    func clearISO() {
        if let oldURL = scopedURL {
            oldURL.stopAccessingSecurityScopedResource()
        }
        scopedURL = nil
        isoURL = nil
        UserDefaults.standard.removeObject(forKey: bookmarkKey)
        message = "Pilih file ISO MotoGP 15."
    }
}
