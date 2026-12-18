import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var library: GameLibrary
    @State private var showingPicker = false
    @State private var showingHelp = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.06, blue: 0.10), Color(red: 0.16, green: 0.08, blue: 0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("MOTOGP 15")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .tracking(1.5)
                            Text("PLAYSTATION 3 • iOS PROJECT")
                                .font(.caption.bold())
                                .tracking(1.5)
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        Spacer()
                        Image(systemName: "flag.checkered")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(.red)
                    }

                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(LinearGradient(colors: [.red.opacity(0.85), .black], startPoint: .topTrailing, endPoint: .bottomLeading))
                        VStack(alignment: .leading, spacing: 6) {
                            Text("RACE YOUR LIMITS")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                            Text("Your MotoGP 15 game hub")
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        .padding(22)

                        Image(systemName: "speedometer")
                            .font(.system(size: 72, weight: .ultraLight))
                            .foregroundStyle(.white.opacity(0.15))
                            .padding(18)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    }
                    .frame(height: 155)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("GAME FILE")
                            .font(.caption.bold())
                            .tracking(1.4)
                            .foregroundStyle(.white.opacity(0.55))
                        Text(library.fileName).font(.headline).lineLimit(1)
                        Text(library.fileSize).font(.caption).foregroundStyle(.white.opacity(0.55))
                        Text(library.message).font(.caption).foregroundStyle(.white.opacity(0.75))
                    }
                    .padding(17)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))

                    Button {
                        showingPicker = true
                    } label: {
                        Label("PILIH FILE ISO", systemImage: "folder")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(.red, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                    }

                    Button {
                        guard library.isoURL != nil else {
                            library.errorMessage = "Pilih file ISO terlebih dahulu."
                            return
                        }
                        library.showingShareSheet = true
                    } label: {
                        Label("BAGIKAN ISO", systemImage: "square.and.arrow.up")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white)
                    }
                    .disabled(library.isoURL == nil)
                    .opacity(library.isoURL == nil ? 0.45 : 1)

                    VStack(alignment: .leading, spacing: 9) {
                        Text("STATUS PROYEK")
                            .font(.caption.bold())
                            .tracking(1.4)
                            .foregroundStyle(.white.opacity(0.55))
                        status("Launcher & pemilih ISO", "Dibuat", true)
                        status("Emulator PS3 terintegrasi", "Belum", false)
                        status("Menjalankan MotoGP 15", "Belum tersedia", false)
                    }
                    .padding(17)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))

                    Button("Batasan dan petunjuk") {
                        showingHelp = true
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity)

                    Text("Aplikasi ini belum menjalankan ISO PS3. Emulator dan kompatibilitas perangkat masih harus diintegrasikan dan diuji.")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)
                }
                .padding(20)
            }
        }
        .fileImporter(
            isPresented: $showingPicker,
            allowedContentTypes: [UTType(filenameExtension: "iso") ?? .data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    library.selectISO(.success(url))
                }
            case .failure(let error):
                library.selectISO(.failure(error))
            }
        }
        .sheet(isPresented: $library.showingShareSheet) {
            if let url = library.isoURL {
                ShareSheet(items: [url]).presentationDetents([.medium, .large])
            }
        }
        .sheet(isPresented: $showingHelp) {
            NavigationStack {
                List {
                    Section("Yang sudah berfungsi") {
                        Text("Memilih file ISO dari aplikasi Files.")
                        Text("Mengingat lokasi file dengan security-scoped bookmark.")
                        Text("Membuka iOS share sheet untuk aplikasi lain yang mendukung.")
                    }
                    Section("Yang belum berfungsi") {
                        Text("Belum ada mesin emulator PS3 di dalam aplikasi.")
                        Text("Share Sheet tidak menjamin emulator menerima atau menjalankan ISO.")
                        Text("IPA hasil build belum ditandatangani dan perlu signing sebelum instalasi.")
                    }
                }
                .navigationTitle("Informasi")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Tutup") { showingHelp = false }
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
        .alert(
            "Perhatian",
            isPresented: Binding(
                get: { library.errorMessage != nil },
                set: { if !$0 { library.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { library.errorMessage = nil }
        } message: {
            Text(library.errorMessage ?? "")
        }
    }

    private func status(_ name: String, _ value: String, _ ready: Bool) -> some View {
        HStack {
            Text(name).font(.subheadline).foregroundStyle(.white.opacity(0.8))
            Spacer()
            Text(value).font(.caption.bold()).foregroundStyle(ready ? .green : .orange)
        }
    }
}
