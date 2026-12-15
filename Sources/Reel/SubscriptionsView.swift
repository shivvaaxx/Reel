import AppKit
import SwiftUI

/// Channels and playlists whose new uploads download automatically.
struct SubscriptionsView: View {
    @Environment(Subscriptions.self) private var subscriptions
    @Environment(\.colorScheme) private var scheme
    @AppStorage("subscriptionHours") private var hours = 6.0
    /// Folder for subscriptions that haven't chosen their own ("" = Reel's download folder).
    @AppStorage(Subscriptions.defaultFolderKey) private var defaultFolderPath = ""
    @State private var link = ""
    @State private var quality = Prefs.defaultQuality
    @State private var latest = 0
    @State private var adding = false
    @State private var error: String?
    @State private var selection: Set<UUID> = []
    @State private var notice: String?

    var body: some View {
        VStack(spacing: 0) {
            addBar
                .padding([.horizontal, .top], Look.Spacing.canvas)
                .padding(.bottom, Look.Spacing.lg)
            if subscriptions.items.isEmpty {
                ContentUnavailableView {
                    Label("No Subscriptions", systemImage: "dot.radiowaves.left.and.right")
                } description: {
                    Text("Paste a YouTube channel or playlist link above. Reel checks it regularly and downloads new videos as they appear.")
                }
                .frame(maxHeight: .infinity)
            } else {
                VStack(spacing: Look.Spacing.xs) {
                    HStack {
                        Text("Checks every \(hoursText)")
                        Spacer()
                        ReelGlassPicker(title: "Check every", selection: $hours, choices: [
                            (1.0, "Hour", nil), (3.0, "3 hours", nil), (6.0, "6 hours", nil),
                            (12.0, "12 hours", nil), (24.0, "Day", nil)
                        ]) {
                            ReelPickerLabel(title: hours == 1 ? "Hour" : hours == 24 ? "Day" : "\(Int(hours)) hours")
                        }
                        .fixedSize()
                        Button("Check Now") { subscriptions.checkAll() }
                            .buttonStyle(.reelGlass)
                    }
                    .font(Look.Typography.callout)
                    .foregroundStyle(Look.Colors.mutedInk(dark: scheme == .dark))
                    .padding(.horizontal, Look.Spacing.lg)
                    .padding(.top, Look.Spacing.md)
                    List(selection: $selection) {
                        Section {
                            ForEach(subscriptions.items) { sub in
                                SubscriptionRow(sub: sub, checking: subscriptions.checking.contains(sub.id),
                                                defaultFolder: defaultFolder) {
                                    downloadExisting(sub)
                                }
                                .tag(sub.id)
                                .contextMenu { menu(for: sub) }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: Look.Spacing.xs, leading: Look.Spacing.md,
                                                          bottom: Look.Spacing.xs, trailing: Look.Spacing.md))
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .onDeleteCommand { subscriptions.remove(selection) }
                }
                .padding(.bottom, Look.Spacing.sm)
                .temperedSheet(in: RoundedRectangle(cornerRadius: Look.Radius.sheet, style: .continuous))
                .padding(.horizontal, Look.Spacing.canvas)
                .padding(.bottom, Look.Spacing.canvas)
            }
        }
    }

    private var defaultFolder: URL {
        defaultFolderPath.isEmpty ? Prefs.downloadFolder : URL(fileURLWithPath: defaultFolderPath, isDirectory: true)
    }

    private var hoursText: String {
        hours == 1 ? "hour" : hours == 24 ? "day" : "\(Int(hours)) hours"
    }

    private var addBar: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.smPlus) {
            ReelLinkField(placeholder: "Channel or playlist link", symbol: "dot.radiowaves.left.and.right",
                          text: $link, onSubmit: add) {
                if adding { ProgressView().controlSize(.small) }
            }

            HStack(spacing: Look.Spacing.md) {
                QualityPicker(quality: $quality)
                ReelGlassPicker(title: "Also download", selection: $latest, choices: [
                    (0, "Only new uploads", nil), (1, "Plus the latest 1", nil),
                    (5, "Plus the latest 5", nil), (10, "Plus the latest 10", nil),
                    (Subscriptions.everything, "Plus everything already there", nil)
                ]) {
                    ReelPickerLabel(title: latest == 0 ? "Only new uploads" :
                                    latest == Subscriptions.everything ? "Plus everything already there" : "Plus the latest \(latest)")
                }
                .fixedSize()
                ReelGlassMenu(heading: "Default folder for subscriptions", items: [
                    .init(title: "Reel's Download Folder", isSelected: defaultFolderPath.isEmpty) { defaultFolderPath = "" },
                    .init(title: "Choose Folder…") {
                        if let url = Self.chooseFolder(startingAt: defaultFolder, forDefault: true) {
                            defaultFolderPath = url.path
                        }
                    },
                    .init(title: "Show in Finder") { Self.reveal(defaultFolder) }
                ]) {
                    HStack(spacing: Look.Spacing.xs) {
                        Label("Default: \(defaultFolder.lastPathComponent)", systemImage: "folder")
                        Image(systemName: "chevron.down").font(.caption2).accessibilityHidden(true)
                    }
                        .padding(.horizontal, Look.Spacing.sm)
                        .frame(minHeight: Look.Sizing.control)
                        .reelGlassPill()
                }
                .fixedSize()
                .help("Where subscriptions save unless you choose a folder for one. Change a single subscription with the folder menu on its row.")
                Spacer()
                Button("Subscribe", systemImage: "plus", action: add)
                    .buttonStyle(.reelGlass(prominent: true))
                    .disabled(link.trimmingCharacters(in: .whitespaces).isEmpty || adding)
            }
            if let error {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .symbolRenderingMode(.multicolor)
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            } else if let notice {
                Label(notice, systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            } else {
                Text(latest == 0
                     ? "Videos already in the channel or playlist are skipped; only ones added from now on download."
                     : "New videos download automatically from now on.")
                    .font(.callout)
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            }
        }
    }

    private func add() {
        guard !link.trimmingCharacters(in: .whitespaces).isEmpty, !adding else { return }
        adding = true
        error = nil
        notice = nil
        Task {
            do {
                // New subscriptions follow the default folder until given their own.
                try await subscriptions.add(link: link, quality: quality, downloadLatest: latest)
                link = ""
            } catch {
                self.error = error.localizedDescription
            }
            adding = false
        }
    }

    static func chooseFolder(startingAt start: URL? = nil, forDefault: Bool = false) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Use Folder"
        panel.message = forDefault
            ? "Choose where subscriptions save unless you pick a folder for one."
            : "Choose where this subscription saves. Videos already in the folder won't be downloaded again."
        panel.directoryURL = start ?? Prefs.downloadFolder
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func reveal(_ folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        NSWorkspace.shared.open(folder)
    }

    private func downloadExisting(_ sub: Subscription) {
        error = nil
        notice = nil
        Task {
            do {
                let count = try await subscriptions.downloadExisting(sub.id)
                notice = count == 0
                    ? "Everything in \(sub.title) is already downloaded or in the list."
                    : "Added \(count) video\(count == 1 ? "" : "s") from \(sub.title) to Downloads."
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    @ViewBuilder
    private func menu(for sub: Subscription) -> some View {
        Button("Check Now") { Task { await subscriptions.check(sub.id) } }
        Button("Download Existing Videos") { downloadExisting(sub) }
        Button(sub.enabled ? "Pause Subscription" : "Resume Subscription") {
            subscriptions.setEnabled(sub.id, !sub.enabled)
        }
        Menu("Quality") {
            ForEach(Quality.allCases) { q in
                Button {
                    subscriptions.setQuality(sub.id, q)
                } label: {
                    if sub.quality == q.rawValue { Label(q.label, systemImage: "checkmark") } else { Text(q.label) }
                }
            }
        }
        Menu("Save To") {
            FolderChoices(sub: sub, defaultFolder: defaultFolder)
        }
        Button("Open in Browser") { if let url = URL(string: sub.link) { NSWorkspace.shared.open(url) } }
        Button("Unsubscribe", role: .destructive) {
            subscriptions.remove(selection.contains(sub.id) ? selection : [sub.id])
        }
    }
}

/// The folder options for one subscription, shared by its row menu and its context menu.
private struct FolderChoices: View {
    @Environment(Subscriptions.self) private var subscriptions
    let sub: Subscription
    let defaultFolder: URL

    var body: some View {
        Button {
            subscriptions.setFolder(sub.id, nil)
        } label: {
            let title = "Default (\(defaultFolder.lastPathComponent))"
            if sub.folder == nil { Label(title, systemImage: "checkmark") } else { Text(title) }
        }
        if let custom = sub.folderURL {
            Button {} label: { Label(custom.lastPathComponent, systemImage: "checkmark") }
        }
        Button("Choose Folder…") {
            if let url = SubscriptionsView.chooseFolder(startingAt: sub.folderURL ?? defaultFolder) {
                subscriptions.setFolder(sub.id, url)
            }
        }
        Button("Show in Finder") { SubscriptionsView.reveal(sub.folderURL ?? defaultFolder) }
    }
}

private struct SubscriptionRow: View {
    @Environment(Subscriptions.self) private var subscriptions
    let sub: Subscription
    let checking: Bool
    let defaultFolder: URL
    let downloadExisting: () -> Void

    var body: some View {
        HStack(spacing: Look.Spacing.md) {
            Thumbnail(url: sub.thumbnailURL, width: 96, placeholder: "dot.radiowaves.left.and.right")
                .opacity(sub.enabled ? 1 : 0.45)
            VStack(alignment: .leading, spacing: Look.Spacing.xs) {
                Text(sub.title).font(.body.weight(.medium)).lineLimit(1)
                Group {
                    if let error = sub.lastError {
                        Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(Look.Colors.adaptiveWarning)
                    } else if !sub.enabled {
                        Text("Paused")
                    } else if checking {
                        Text("Checking for new uploads…")
                    } else {
                        Text(detail)
                    }
                }
                .font(.callout)
                .foregroundStyle(Look.Colors.adaptiveMutedInk)
                .lineLimit(1)
            }
            Spacer()
            ReelGlassMenu(items: folderItems) {
                HStack(spacing: Look.Spacing.xs) {
                    Label((sub.folderURL ?? defaultFolder).lastPathComponent,
                          systemImage: sub.folder == nil ? "folder" : "folder.fill")
                    Image(systemName: "chevron.down").font(.caption2).accessibilityHidden(true)
                }
                    .padding(.horizontal, Look.Spacing.md)
                    .frame(minHeight: Look.Sizing.control)
                    .reelGlassPill()
            }
            .fixedSize()
            .help(sub.folder == nil
                  ? "Saving to the default folder. Choose a folder just for \(sub.title)."
                  : "Saving to \(sub.folderURL?.path ?? ""). Only \(sub.title) uses this folder.")
            if checking {
                ProgressView().controlSize(.small)
            } else if sub.enabled {
                Button("Download Existing", systemImage: "arrow.down.circle", action: downloadExisting)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.reelGlass)
                    .help("Download the videos already in \(sub.title)")
            }
        }
        .padding(Look.Spacing.sm)
        .quietCard()
    }

    private var folderItems: [ReelGlassMenuItem] {
        var items: [ReelGlassMenuItem] = [
            .init(title: "Default (\(defaultFolder.lastPathComponent))", isSelected: sub.folder == nil) {
                subscriptions.setFolder(sub.id, nil)
            }
        ]
        if let custom = sub.folderURL {
            items.append(.init(title: custom.lastPathComponent, isSelected: true) {})
        }
        items.append(.init(title: "Choose Folder…") {
            if let url = SubscriptionsView.chooseFolder(startingAt: sub.folderURL ?? defaultFolder) {
                subscriptions.setFolder(sub.id, url)
            }
        })
        items.append(.init(title: "Show in Finder") { SubscriptionsView.reveal(sub.folderURL ?? defaultFolder) })
        return items
    }

    private var detail: String {
        var parts = [Quality(rawValue: sub.quality)?.label ?? "Best"]
        switch sub.downloadedCount {
        case 0: parts.append("waiting for new videos")
        case 1: parts.append("1 downloaded")
        default: parts.append("\(sub.downloadedCount) downloaded")
        }
        if let checked = sub.lastChecked {
            parts.append("checked \(checked.formatted(.relative(presentation: .named)))")
        }
        return parts.joined(separator: " · ")
    }
}
