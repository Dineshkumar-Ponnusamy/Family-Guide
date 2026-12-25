import FamilyGuideCore
import SwiftUI
import UniformTypeIdentifiers

public struct BackupFileDocument: FileDocument {
    public static var readableContentTypes: [UTType] { [.json, .html, .plainText] }
    public var text: String

    public init(text: String) {
        self.text = text
    }

    public init(configuration: ReadConfiguration) throws {
        let data = configuration.file.regularFileContents ?? Data()
        self.text = String(decoding: data, as: UTF8.self)
    }

    public func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

public struct SummarySheetView: View {
    let store: GuideStore
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            ScrollView {
                Text(store.exportExecutiveSummaryText())
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("1-Page Executive Summary")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .automatic) {
                    ShareLink(item: store.exportExecutiveSummaryText()) {
                        Label("Share / Print", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .frame(minWidth: 520, minHeight: 460)
    }
}

public struct PrintSheetsView: View {
    let store: GuideStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSheet = "summary"

    private let options: [(id: String, title: String)] = [
        ("summary", "1-Page Executive Summary"),
        ("er", "ER & Medical Grab Sheet"),
        ("caregiver", "Caregiver Briefing"),
        ("cover", "Cover Sheet"),
        ("money", "Money & Insurance Map"),
        ("pros", "Pro Finder / Advisors"),
        ("recovery", "Recovery Cards Instructions"),
        ("full", "Full Guide (Combined)")
    ]

    private var currentText: String {
        switch selectedSheet {
        case "er": return store.exportErGrabSheetText()
        case "caregiver": return store.exportCaregiverSheetText()
        case "cover": return store.exportCoverSheetText()
        case "money": return store.exportMoneySheetText()
        case "pros": return store.exportProFinderSheetText()
        case "recovery": return store.exportRecoveryCardsSheetText()
        case "full": return store.exportFullGuideText()
        default: return store.exportExecutiveSummaryText()
        }
    }

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Picker("Sheet", selection: $selectedSheet) {
                    ForEach(options, id: \.id) { opt in
                        Text(opt.title).tag(opt.id)
                    }
                }
                .pickerStyle(.menu)

                ScrollView {
                    Text(currentText)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color.secondary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding()
            .navigationTitle("Print & Share Sheets")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .automatic) {
                    ShareLink(item: currentText) {
                        Label("Share / Print", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .frame(minWidth: 560, minHeight: 480)
    }
}

public struct ErGrabSheetView: View {
    let store: GuideStore
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            ScrollView {
                Text(store.exportErGrabSheetText())
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("1-Page ER & Medical Grab Sheet")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .automatic) {
                    ShareLink(item: store.exportErGrabSheetText()) {
                        Label("Share / Print", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .frame(minWidth: 520, minHeight: 420)
    }
}

public struct PhotosSheetView: View {
    @ObservedObject var store: GuideStore
    @Environment(\.dismiss) private var dismiss
    @State private var showImporter = false
    @State private var newLabel = ""
    @State private var statusMsg = ""
    @State private var isError = false
    @State private var editingId: String?
    @State private var editingLabel = ""

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    TextField("Photo label (e.g. Shutoff valve)", text: $newLabel)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        showImporter = true
                    } label: {
                        Label("Add Photo", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(store.state.photos.count >= 10)
                }
                Text("\(store.state.photos.count)/10 reference photos saved offline in backups (PNG/JPEG/WebP/GIF).")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !statusMsg.isEmpty {
                    Text(statusMsg)
                        .font(.caption)
                        .foregroundColor(isError ? Theme.tomato : .green)
                }

                if store.state.photos.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No reference photos yet.")
                            .font(.headline)
                        Text("Add up to 10 photos of shutoff valves, breaker panels, IDs, or pet meds.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    List {
                        ForEach(store.state.photos) { photo in
                            HStack(spacing: 12) {
                                photoThumbnail(dataUrl: photo.dataUrl)
                                    .frame(width: 64, height: 64)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3), lineWidth: 1))

                                if editingId == photo.id {
                                    TextField("Label", text: $editingLabel)
                                        .textFieldStyle(.roundedBorder)
                                    Button("Save") {
                                        store.renamePhoto(id: photo.id, label: editingLabel)
                                        editingId = nil
                                        statusMsg = "Label updated."
                                        isError = false
                                    }
                                    .buttonStyle(.borderedProminent)
                                    Button("Cancel") { editingId = nil }
                                } else {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(photo.label).font(.headline)
                                        Text(photo.id).font(.caption2).foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Button {
                                        editingId = photo.id
                                        editingLabel = photo.label
                                    } label: {
                                        Image(systemName: "pencil")
                                    }
                                    .buttonStyle(.borderless)
                                    Button(role: .destructive) {
                                        store.deletePhoto(id: photo.id)
                                        statusMsg = "Removed photo."
                                        isError = false
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .padding()
            .navigationTitle("Reference Photos")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.image]) { result in
                switch result {
                case .success(let url):
                    let accessed = url.startAccessingSecurityScopedResource()
                    defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let data = try Data(contentsOf: url)
                        let mime = mimeType(for: url)
                        let dataUrl = "data:\(mime);base64,\(data.base64EncodedString())"
                        let label = newLabel.trimmingCharacters(in: .whitespacesAndNewlines)
                        let fallback = url.deletingPathExtension().lastPathComponent
                        if store.addPhoto(label: label.isEmpty ? fallback : label, dataUrl: dataUrl) != nil {
                            newLabel = ""
                            statusMsg = "Photo added."
                            isError = false
                        } else {
                            statusMsg = store.state.photos.count >= 10 ? "Maximum of 10 photos reached." : "Unsupported image format."
                            isError = true
                        }
                    } catch {
                        statusMsg = "Failed to read image: \(error.localizedDescription)"
                        isError = true
                    }
                case .failure(let err):
                    statusMsg = err.localizedDescription
                    isError = true
                }
            }
        }
        .frame(minWidth: 520, minHeight: 460)
    }

    private func mimeType(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "jpg", "jpeg": return "image/jpeg"
        case "png": return "image/png"
        case "webp": return "image/webp"
        case "gif": return "image/gif"
        default: return "image/png"
        }
    }

    @ViewBuilder
    private func photoThumbnail(dataUrl: String) -> some View {
        if let comma = dataUrl.firstIndex(of: ","),
           let data = Data(base64Encoded: String(dataUrl[dataUrl.index(after: comma)...])) {
            #if canImport(UIKit)
            if let img = UIImage(data: data) {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                Color.secondary.opacity(0.2)
            }
            #elseif canImport(AppKit)
            if let img = NSImage(data: data) {
                Image(nsImage: img).resizable().scaledToFill()
            } else {
                Color.secondary.opacity(0.2)
            }
            #else
            Color.secondary.opacity(0.2)
            #endif
        } else {
            Color.secondary.opacity(0.2)
        }
    }
}

public struct ReadinessSheetView: View {
    @ObservedObject var store: GuideStore
    let onAction: (String?, String?, String?) -> Void
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        let audit = store.computeAudit()
        NavigationStack {
            List {
                Section("Readiness Checks") {
                    ForEach(audit) { item in
                        HStack(alignment: .top, spacing: 10) {
                            Circle()
                                .fill(item.sev == .high ? Theme.tomato : (item.sev == .med ? Theme.sun : .green))
                                .frame(width: 10, height: 10)
                                .padding(.top, 6)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title).font(.headline)
                                Text(item.detail).font(.caption).foregroundColor(Theme.ink2Fg(store.state.highContrast))
                            }
                            Spacer()
                            if item.sev != .ok && (item.tab != nil || item.act != nil) {
                                Button("Fix →") {
                                    dismiss()
                                    onAction(item.tab, item.block, item.act)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                }
                Section("10-Minute Family Fire Drill") {
                    ForEach(store.data.FIRE_DRILL) { fd in
                        let checked = store.state.fireDrill[fd.id] ?? false
                        Button {
                            store.state.fireDrill[fd.id] = !checked
                            store.save()
                        } label: {
                            HStack(alignment: .top) {
                                Image(systemName: checked ? "checkmark.square.fill" : "square")
                                VStack(alignment: .leading) {
                                    Text(fd.t).strikethrough(checked)
                                    Text(fd.d).font(.caption).foregroundColor(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    Button("Mark Fire Drill Complete") {
                        store.state.lastDryRun = ISO8601DateFormatter().string(from: Date())
                        store.save()
                        store.statusToast = "Family fire drill recorded"
                    }
                }
            }
            .navigationTitle("Readiness & Fire Drill")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .frame(minWidth: 560, minHeight: 500)
    }
}

public struct SearchSheetView: View {
    let store: GuideStore
    let onSelect: (SearchHit) -> Void
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        let hits = store.search(query)
        NavigationStack {
            List(hits) { h in
                Button {
                    dismiss()
                    onSelect(h)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(h.tabLabel.uppercased()).font(.caption2.monospaced()).foregroundColor(Theme.sky)
                        Text(h.title).font(.headline)
                        if !h.sub.isEmpty { Text(h.sub).font(.caption).foregroundColor(Theme.ink2Fg(store.state.highContrast)).lineLimit(2) }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search guide ($1M, AILA, crypto, SSN, fever…)")
            .navigationTitle("Search Guide")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Close") { dismiss() } } }
        }
        .frame(minWidth: 520, minHeight: 420)
    }
}

public struct BackupSheetView: View {
    @ObservedObject var store: GuideStore
    @State private var pw1 = ""
    @State private var pw2 = ""
    @State private var makeCards = false
    @State private var cards: [String] = []
    @State private var exportedPayload: String?
    @State private var exportAsHtml = false
    @State private var showExporter = false
    @State private var errMsg: String?
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            Form {
                Section("Passphrase (min 8 characters)") {
                    SecureField("Passphrase", text: $pw1)
                    SecureField("Confirm passphrase", text: $pw2)
                    Button("Generate 6-word Diceware Passphrase") {
                        let pw = CryptoEngine.generatePassphrase(wordCount: 6, words: store.data.DICE_WORDS)
                        pw1 = pw
                        pw2 = pw
                    }
                    Toggle("Also create 2-of-3 Shamir Split Recovery Cards", isOn: $makeCards)
                }
                if let errMsg {
                    Text(errMsg).foregroundColor(.red)
                }
                if !cards.isEmpty {
                    Section("2-of-3 Recovery Cards (Store Separately)") {
                        ForEach(Array(cards.enumerated()), id: \.offset) { idx, c in
                            VStack(alignment: .leading) {
                                Text("Card \(idx + 1) of 3").font(.caption.bold())
                                Text(c).font(.caption.monospaced()).textSelection(.enabled)
                            }
                        }
                    }
                }
                Section {
                    Button("Encrypt & Save Backup File (.json)") {
                        prepareExport(asHtml: false)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.inkFg(store.state.highContrast))
                    Button("Encrypt & Save Standalone Backup (.html)") {
                        prepareExport(asHtml: true)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .navigationTitle("Save Locked Backup")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .fileExporter(
                isPresented: $showExporter,
                document: BackupFileDocument(text: exportedPayload ?? ""),
                contentType: exportAsHtml ? .html : .json,
                defaultFilename: exportAsHtml ? "family-field-guide-backup.html" : "family-field-guide-backup.json"
            ) { result in
                switch result {
                case .success:
                    errMsg = nil
                    store.statusToast = exportAsHtml ? "Standalone HTML backup saved" : "Locked backup saved"
                case .failure(let error):
                    errMsg = "Could not save backup file: \(error.localizedDescription)"
                }
            }
        }
        .frame(minWidth: 520, minHeight: 440)
    }

    private func prepareExport(asHtml: Bool) {
        do {
            guard pw1.count >= 8 else { throw CryptoEngineError.invalidPassphrase }
            guard pw1 == pw2 else { errMsg = "Passphrases do not match."; return }
            let now = ISO8601DateFormatter().string(from: Date())
            store.state.lastBackup = now
            if store.state.updated == nil { store.state.updated = now }
            let pkg = try CryptoEngine.encrypt(state: store.state, passphrase: pw1)
            if asHtml {
                exportedPayload = try CryptoEngine.buildStandaloneBackupHtml(package: pkg)
            } else {
                let data = try JSONEncoder().encode(pkg)
                exportedPayload = String(decoding: data, as: UTF8.self)
            }
            exportAsHtml = asHtml
            if makeCards { cards = try CryptoEngine.sssSplit2of3(secret: pw1) }
            errMsg = nil
            store.save(touch: false)
            showExporter = true
        } catch {
            errMsg = error.localizedDescription
        }
    }
}

public struct RestoreSheetView: View {
    @ObservedObject var store: GuideStore
    @State private var rawPayload = ""
    @State private var passphrase = ""
    @State private var useCards = false
    @State private var cardA = ""
    @State private var cardB = ""
    @State private var unlockedIncoming: GuideState?
    @State private var mergePlan: MergePlan?
    @State private var showImporter = false
    @State private var errMsg: String?
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            Form {
                if let incoming = unlockedIncoming, let plan = mergePlan {
                    Section("Backup Unlocked — Smart Merge") {
                        Text("+\(plan.newFields) new fields · +\(plan.newRows) rows · +\(plan.newTabs) sections · +\(plan.newChecks) checks")
                        if !plan.conflictFields.isEmpty {
                            Text("\(plan.conflictFields.count) conflicting field(s): \(plan.conflictFields.map(\.label).prefix(5).joined(separator: ", "))")
                                .foregroundColor(Theme.tomato)
                        }
                        Button("Smart Merge (Keep My Edits on Conflicts)") {
                            store.applyMerge(incoming: incoming, overwriteConflicts: false)
                            dismiss()
                        }
                        Button("Smart Merge (Prefer Backup on Conflicts)") {
                            store.applyMerge(incoming: incoming, overwriteConflicts: true)
                            dismiss()
                        }
                        Button("Replace Everything on This Device", role: .destructive) {
                            store.state = incoming
                            store.normalize()
                            store.save(touch: false)
                            store.statusToast = "Backup loaded"
                            dismiss()
                        }
                    }
                } else {
                    Section("1. Choose .json or .html Backup") {
                        Button("Choose Backup File (.json / .html)") { showImporter = true }
                        TextField("Or paste encrypted JSON text", text: $rawPayload, axis: .vertical)
                    }
                    Section("2. Unlock") {
                        Toggle("Unlock with 2 Recovery Cards instead", isOn: $useCards)
                        if useCards {
                            TextField("Card A (FFG-1-...)", text: $cardA)
                            TextField("Card B (FFG-2-...)", text: $cardB)
                        } else {
                            SecureField("Passphrase", text: $passphrase)
                        }
                        if let errMsg { Text(errMsg).foregroundColor(.red) }
                        Button("Unlock Backup") {
                            do {
                                let pkg = try CryptoEngine.parseBackupPayload(from: rawPayload)
                                let pw = useCards ? try CryptoEngine.sssCombine2of3(cardA, cardB) : passphrase
                                let inc = try CryptoEngine.decrypt(package: pkg, passphrase: pw)
                                if !store.hasAnyContent {
                                    store.state = inc
                                    store.normalize()
                                    store.save(touch: false)
                                    store.statusToast = "Backup opened"
                                    dismiss()
                                } else {
                                    unlockedIncoming = inc
                                    mergePlan = store.computeMergePlan(incoming: inc)
                                    errMsg = nil
                                }
                            } catch {
                                errMsg = error.localizedDescription
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.inkFg(store.state.highContrast))
                    }
                }
            }
            .navigationTitle("Open / Merge Backup")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json, .html, .plainText]) { res in
                if case .success(let url) = res,
                   url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    if let txt = try? String(contentsOf: url, encoding: .utf8) {
                        rawPayload = txt
                    }
                }
            }
        }
        .frame(minWidth: 520, minHeight: 440)
    }
}

public struct NewSectionSheetView: View {
    @ObservedObject var store: GuideStore
    @State private var name = ""
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            List {
                Section("Custom Blank Section") {
                    TextField("Section name (e.g. Farm, Boat, Collectibles)", text: $name)
                    Button("Add Blank Section") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        store.addCustomSection(name: trimmed)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                Section("Or Start From a Template") {
                    ForEach(store.data.SECTION_TEMPLATES) { tpl in
                        Button {
                            store.applySectionTemplate(tpl)
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(tpl.name).font(.headline)
                                Text(tpl.desc).font(.caption).foregroundColor(Theme.ink2Fg(store.state.highContrast))
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add a Section")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
        .frame(minWidth: 520, minHeight: 460)
    }
}
