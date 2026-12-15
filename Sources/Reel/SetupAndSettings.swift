import AppKit
import SwiftUI

/// First-run screen while Reel fetches its private tools.
struct EngineSetupView: View {
    @Environment(Engine.self) private var engine
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: Look.Spacing.xl) {
            VStack(spacing: Look.Spacing.xsPlus) {
                Text(isFailed ? "Reel Couldn't Finish Setting Up" : "Getting Reel Ready")
                    .font(.title2.weight(.semibold))
                Text(isFailed ? failureMessage
                              : "Reel is downloading the tools it uses to fetch videos. This only happens once.")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 360)
            }

            VStack(spacing: Look.Spacing.xs) {
                ForEach(engine.installQueue) { component in
                    HStack(spacing: Look.Spacing.md) {
                        statusIcon(for: component)
                            .frame(width: 20)
                        VStack(alignment: .leading, spacing: Look.Spacing.px1) {
                            Text(component.displayName).font(.body.weight(.medium))
                            Text(component.role).font(.caption).foregroundStyle(Look.Colors.adaptiveMutedInk)
                        }
                        Spacer()
                        if engine.currentComponent == component, component.reportsProgress {
                            Text(engine.componentProgress, format: .percent.precision(.fractionLength(0)))
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(Look.Colors.adaptiveMutedInk)
                        }
                    }
                    .padding(.vertical, Look.Spacing.sm)
                    .padding(.horizontal, Look.Spacing.md)
                }
            }
            .frame(width: 380)
            .padding(.vertical, Look.Spacing.xs)
            .quietCard()

            if isFailed {
                Button("Try Again") {
                    Task { await engine.prepare() }
                }
                .buttonStyle(.reelGlass(prominent: true))
                .controlSize(.large)
            }
        }
        .padding(Look.Spacing.canvas + Look.Spacing.lg)
        .temperedSheet(in: RoundedRectangle(cornerRadius: Look.Radius.sheet, style: .continuous))
    }

    private var isFailed: Bool { engine.phase.isFailure }

    private var failureMessage: String {
        if case .failed(let message) = engine.phase { message } else { "" }
    }

    @ViewBuilder
    private func statusIcon(for component: Component) -> some View {
        if engine.installedThisRun.contains(component) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        } else if engine.currentComponent == component {
            if component.reportsProgress {
                ProgressView(value: engine.componentProgress)
                    .progressViewStyle(.circular)
                    .controlSize(.small)
            } else {
                ProgressView().controlSize(.small)
            }
        } else if isFailed {
            Image(systemName: "exclamationmark.circle").foregroundStyle(Look.Colors.adaptiveMutedInk)
        } else {
            Image(systemName: "circle").foregroundStyle(.tertiary)
        }
    }
}

struct SettingsView: View {
    private enum Page { case general, downloads, accounts, engine, support }
    @State private var page: Page = .general

    var body: some View {
        VStack(spacing: Look.Spacing.md) {
            ReelNavPill([
                .init(item: .general, title: "General"),
                .init(item: .downloads, title: "Downloads"),
                .init(item: .accounts, title: "Accounts"),
                .init(item: .engine, title: "Engine"),
                .init(item: .support, title: "Support")
            ], selection: $page, label: "Settings")
            .fixedSize()

            ScrollView {
                Group {
                    switch page {
                    case .general: GeneralSettings()
                    case .downloads: DownloadSettings()
                    case .accounts: AccountSettings()
                    case .engine: EngineSettings()
                    case .support: SupportSettings()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Look.Spacing.lg)
            }
            .id(page)
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassSheet()
        }
        .padding(.horizontal, Look.Spacing.regularSide)
        .padding(.vertical, Look.Spacing.lg)
        .frame(width: 500, height: 600)
        .reelPickerHost()
        .buttonStyle(.reelGlass)
        .toggleStyle(ReelSwitchToggleStyle())
        .labeledContentStyle(ReelRowStyle())
        .foregroundStyle(Look.Colors.adaptiveInk)
        .tint(Look.Colors.adaptiveAccentText)
        .deskBackground()
        .clearToolbar()
    }
}

private struct SettingsGroup<Content: View, Header: View, Footer: View>: View {
    private let content: Content
    private let header: Header
    private let footer: Footer

    init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header,
         @ViewBuilder footer: () -> Footer) {
        self.content = content()
        self.header = header()
        self.footer = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.xs) {
            header
                .font(Look.Typography.caption.weight(.medium))
                .foregroundStyle(Look.Colors.adaptiveMutedInk)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Look.Spacing.md) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Look.Spacing.md)
                .quietCard()
            footer
                .font(Look.Typography.caption)
                .foregroundStyle(Look.Colors.adaptiveMutedInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension SettingsGroup where Header == EmptyView, Footer == EmptyView {
    init(@ViewBuilder content: () -> Content) {
        self.init(content: content, header: { EmptyView() }, footer: { EmptyView() })
    }
}

private extension SettingsGroup where Header == Text, Footer == EmptyView {
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, header: { Text(title) }, footer: { EmptyView() })
    }
}

private extension SettingsGroup where Header == EmptyView {
    init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.init(content: content, header: { EmptyView() }, footer: footer)
    }
}

private struct GeneralSettings: View {
    @AppStorage("downloadFolder") private var downloadFolder = ""
    @AppStorage("maxConcurrent") private var maxConcurrent = 3
    @AppStorage("notify") private var notify = true
    @AppStorage("suggestClipboard") private var suggestClipboard = true
    @AppStorage("showInDock") private var showInDock = true
    @AppStorage("showInMenuBar") private var showInMenuBar = true
    @AppStorage("resumeOnLaunch") private var resumeOnLaunch = true
    @AppStorage("handoffStartsImmediately") private var handoffStartsImmediately = true
    @State private var copiedBookmarklet = false

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.lg) {
            SettingsGroup {
                Toggle(isOn: $showInMenuBar) {
                    Text("Show Reel in the menu bar")
                    Text("Drop links onto the icon to download them, and click it to check progress without leaving the app you're in.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                .disabled(!showInDock)
                Toggle(isOn: $showInDock) {
                    Text("Show Reel in the Dock")
                    Text("Turn off to keep Reel only in the menu bar.")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .onChange(of: showInDock) { _, dock in
                if !dock { showInMenuBar = true }
                Shared.applyPresence()
            }
            .onChange(of: showInMenuBar) { _, _ in Shared.applyPresence() }

            SettingsGroup {
                LabeledContent("Save downloads to") {
                    HStack(spacing: Look.Spacing.sm) {
                        Label {
                            Text(Prefs.downloadFolder.lastPathComponent)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        } icon: {
                            Image(nsImage: NSWorkspace.shared.icon(forFile: Prefs.downloadFolder.path))
                                .resizable()
                                .frame(width: Look.Spacing.lg, height: Look.Spacing.lg)
                        }
                        Button("Choose…", action: chooseFolder)
                            .layoutPriority(1)
                    }
                }
                LabeledContent("Download at once") {
                    ReelGlassPicker(title: "Download at once", selection: $maxConcurrent,
                                    choices: (1...5).map { ($0, "\($0)", nil) }) {
                        ReelPickerLabel(title: "\(maxConcurrent)")
                    }
                }
                Toggle("Notify me when a download finishes", isOn: $notify)
                Toggle(isOn: $suggestClipboard) {
                    Text("Offer to use copied links")
                    Text("Reel only checks whether a link was copied; it reads the clipboard when you click the button.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                Toggle(isOn: $resumeOnLaunch) {
                    Text("Continue unfinished downloads when Reel opens")
                    Text("Downloads interrupted by quitting pick up where they left off.")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            SettingsGroup {
                Toggle(isOn: $handoffStartsImmediately) {
                    Text("Start links sent from other apps right away")
                    Text("Applies to the Services menu, the Share menu, the Safari button and the bookmarklet. Off: they open in Reel for a preview first.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                LabeledContent {
                    Button(copiedBookmarklet ? "Copied" : "Copy Bookmarklet") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(Handoff.bookmarklet, forType: .string)
                        copiedBookmarklet = true
                    }
                } label: {
                    Text("Bookmarklet for any browser")
                    Text("Make a bookmark, paste this as its address, and click it on any video page to send it to Reel.")
                }
            } header: {
                Text("From Other Apps")
            } footer: {
                Text("Select a link in any app and choose Services › Download with Reel.")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            }
        }
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.directoryURL = Prefs.downloadFolder
        panel.prompt = "Choose"
        if panel.runModal() == .OK, let url = panel.url {
            downloadFolder = url.path
        }
    }
}

private struct DownloadSettings: View {
    @AppStorage("defaultQuality") private var defaultQuality = Quality.best.rawValue
    @AppStorage("audioFormat") private var audioFormat = AudioFormat.m4a.rawValue
    @AppStorage("compatible") private var compatible = true
    @AppStorage("embedDetails") private var embedDetails = true
    @AppStorage("subtitles") private var subtitles = false
    @AppStorage("subtitleLanguage") private var subtitleLanguage = "en"
    @AppStorage("connections") private var connections = 8
    @AppStorage("proxy") private var proxy = ""
    @AppStorage("hevc4K") private var hevc4K = true
    @AppStorage("limitRate") private var limitRate = false
    @AppStorage("rateLimitMB") private var rateLimitMB = 5.0
    @AppStorage("scheduleEnabled") private var scheduleEnabled = false
    @AppStorage("scheduleStart") private var scheduleStart = 60
    @AppStorage("scheduleEnd") private var scheduleEnd = 420
    @AppStorage("pauseOnCostlyNetwork") private var pauseOnCostlyNetwork = true
    @AppStorage("photosMode") private var photosMode = Integrations.PhotosMode.off.rawValue
    @AppStorage("addToMusic") private var addToMusic = false

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.lg) {
            SettingsGroup {
                LabeledContent("Default quality") {
                    ReelGlassPicker(title: "Default quality", selection: $defaultQuality,
                                    choices: Quality.allCases.map { ($0.rawValue, $0.label, nil) }) {
                        ReelPickerLabel(title: Quality(rawValue: defaultQuality)?.label ?? defaultQuality)
                    }
                }
                LabeledContent {
                    ReelGlassPicker(title: "Accelerate downloads", selection: $connections,
                                    choices: [(1, "Off", nil), (4, "4 connections", nil),
                                              (8, "8 connections", nil), (16, "16 connections", nil)]) {
                        ReelPickerLabel(title: connections == 1 ? "Off" : "\(connections) connections")
                    }
                } label: {
                    Text("Accelerate downloads")
                    Text("Splits each video into segments and downloads them at the same time, like a download manager. Often several times faster, especially on YouTube.")
                }
                LabeledContent("Audio format") {
                    ReelGlassPicker(title: "Audio format", selection: $audioFormat,
                                    choices: AudioFormat.allCases.map { ($0.rawValue, $0.label, nil) }) {
                        ReelPickerLabel(title: AudioFormat(rawValue: audioFormat)?.label ?? audioFormat)
                    }
                }
            }
            SettingsGroup {
                Toggle(isOn: $compatible) {
                    Text("Prefer QuickTime-compatible video")
                    Text("Files play in QuickTime, Photos and on iPhone and iPad.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                if compatible {
                    Toggle(isOn: $hevc4K) {
                        Text("Keep 4K by converting to HEVC")
                        Text("YouTube's 4K is only offered in formats QuickTime can't play. Reel downloads it and converts it with your Mac's video encoder. Off: limit to 1080p H.264.")
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Toggle(isOn: $embedDetails) {
                    Text("Add artwork, chapters and details")
                    Text("Embeds the thumbnail, title, channel and chapters into the file.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                Toggle("Include subtitles", isOn: $subtitles)
                if subtitles {
                    TextField("Subtitle language", text: $subtitleLanguage, prompt: Text("en"))
                        .reelGlassField()
                }
            }
            SettingsGroup {
                LabeledContent {
                    ReelGlassPicker(title: "Add to Photos", selection: $photosMode,
                                    choices: Integrations.PhotosMode.allCases.map { ($0.rawValue, $0.label, nil) }) {
                        ReelPickerLabel(title: Integrations.PhotosMode(rawValue: photosMode)?.label ?? photosMode)
                    }
                } label: {
                    Text("Add to Photos")
                    Text("Copies downloaded photos (and optionally playable videos) into your Photos library.")
                }
                Toggle(isOn: $addToMusic) {
                    Text("Add audio downloads to Music")
                    Text("Audio-only downloads appear in your Music library with their artwork.")
                        .fixedSize(horizontal: false, vertical: true)
                }
            } header: {
                Text("After Downloading")
            } footer: {
                Text("Files are always kept in your downloads folder too.")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            }
            SettingsGroup("Speed") {
                Toggle("Limit download speed", isOn: $limitRate)
                if limitRate {
                    LabeledContent("Maximum") {
                        HStack(spacing: Look.Spacing.sm) {
                            TextField("", value: $rateLimitMB, format: .number.precision(.fractionLength(0...1)))
                                .reelGlassField()
                                .frame(width: 60)
                                .multilineTextAlignment(.trailing)
                            Text("MB/s")
                            Stepper("", value: $rateLimitMB, in: 0.5...500, step: 0.5).labelsHidden()
                        }
                    }
                    Text("Limited downloads use a single connection, so the accelerator is off while this is on.")
                        .font(Look.Typography.caption)
                        .foregroundStyle(Look.Colors.adaptiveMutedInk)
                }
            }
            SettingsGroup("Schedule") {
                Toggle(isOn: $scheduleEnabled) {
                    Text("Only download during set hours")
                    Text("New and paused downloads wait until the window opens, and pause when it closes.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                if scheduleEnabled {
                    LabeledContent("From") {
                        DatePicker("From", selection: minutes($scheduleStart), displayedComponents: .hourAndMinute)
                            .datePickerStyle(.field)
                            .labelsHidden()
                    }
                    LabeledContent("Until") {
                        DatePicker("Until", selection: minutes($scheduleEnd), displayedComponents: .hourAndMinute)
                            .datePickerStyle(.field)
                            .labelsHidden()
                    }
                }
                Toggle(isOn: $pauseOnCostlyNetwork) {
                    Text("Wait on Personal Hotspot or Low Data Mode")
                    Text("Saves your mobile data. Downloads continue when you're back on regular Wi-Fi.")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .onChange(of: scheduleEnabled) { Shared.queue.applyHold() }
            .onChange(of: scheduleStart) { Shared.queue.applyHold() }
            .onChange(of: scheduleEnd) { Shared.queue.applyHold() }
            .onChange(of: pauseOnCostlyNetwork) { Shared.queue.applyHold() }
            SettingsGroup {
                TextField("Proxy", text: $proxy, prompt: Text("None"))
                    .reelGlassField()
            } footer: {
                Text("For videos blocked in your country. Enter a proxy address such as socks5://127.0.0.1:1080 or http://host:port. Leave empty to connect directly.")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            }
        }
    }
}

private func minutes(_ value: Binding<Int>) -> Binding<Date> {
    Binding(get: { Schedule.date(fromMinutes: value.wrappedValue) },
            set: { value.wrappedValue = Schedule.minutes(from: $0) })
}

private struct AccountSettings: View {
    @AppStorage("cookieBrowser") private var cookieBrowser = "none"
    @State private var signInSites = Prefs.signInSites
    @State private var safariBlocked = false

    /// True when macOS denies Reel read access to Safari's cookie file (no Full Disk Access).
    private static func safariCookiesDenied() -> Bool {
        let home = NSHomeDirectory()
        for path in ["/Library/Containers/com.apple.Safari/Data/Library/Cookies/Cookies.binarycookies",
                     "/Library/Cookies/Cookies.binarycookies"] {
            let fd = open(home + path, O_RDONLY)
            if fd >= 0 { close(fd); return false }
            if errno != ENOENT { return true }
        }
        return false
    }

    private let browsers: [(id: String, name: String)] = [
        ("none", "Don't Use a Sign-In"),
        ("safari", "Safari"),
        ("chrome", "Google Chrome"),
        ("firefox", "Firefox"),
        ("brave", "Brave"),
        ("edge", "Microsoft Edge"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.lg) {
            SettingsGroup {
                LabeledContent("Use sign-in from") {
                    ReelGlassPicker(title: "Use sign-in from", selection: $cookieBrowser,
                                    choices: browsers.map { ($0.id, $0.name, nil) }) {
                        ReelPickerLabel(title: browsers.first { $0.id == cookieBrowser }?.name ?? cookieBrowser)
                    }
                }
            } footer: {
                Text("Some posts and videos are only shown to signed-in people (Instagram, TikTok, age-restricted or members-only YouTube). Reel can borrow your browser's sign-in for the sites you tick below. It's read on your Mac by the download tools and never sent anywhere else.")
                    .foregroundStyle(Look.Colors.adaptiveMutedInk)
            }

            if cookieBrowser != "none" {
                SettingsGroup("Use it for") {
                    ForEach(Prefs.signInSiteKeys, id: \.key) { site in
                        Toggle(site.name, isOn: Binding(
                            get: { signInSites.contains(site.key) },
                            set: { on in
                                var sites = signInSites
                                if on { sites.insert(site.key) } else { sites.remove(site.key) }
                                UserDefaults.standard.set(Array(sites).sorted(), forKey: "signInSites")
                                signInSites = sites
                            }
                        ))
                    }
                }
            }

            if cookieBrowser == "safari" && safariBlocked {
                SettingsGroup {
                    LabeledContent {
                        Button("Open Settings…") {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_AllFiles")!)
                        }
                    } label: {
                        Text("Safari needs Full Disk Access")
                        Text("macOS keeps Safari's sign-ins private. Add Reel under Privacy & Security › Full Disk Access.")
                    }
                }
            } else if cookieBrowser != "none" && cookieBrowser != "safari" {
                SettingsGroup {
                    Text("The first time, macOS may ask whether Reel can use your browser's saved data. Choose Always Allow.")
                        .foregroundStyle(Look.Colors.adaptiveMutedInk)
                }
            }
        }
        .onAppear { safariBlocked = Self.safariCookiesDenied() }
        .onChange(of: cookieBrowser) { safariBlocked = Self.safariCookiesDenied() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            safariBlocked = Self.safariCookiesDenied()
        }
    }
}

private struct SupportSettings: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.lg) {
            SettingsGroup {
                VStack(spacing: Look.Spacing.smPlus) {
                    Text("Reel is free and open source")
                        .font(Look.Typography.headline)
                    Text("If it saves you time, you can support its development. Every coffee helps keep Reel updated as sites change.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Look.Colors.adaptiveMutedInk)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Look.Spacing.sm)
            }
            SettingsGroup {
                LabeledContent {
                    Button("Buy Me a Coffee…") { NSWorkspace.shared.open(Support.kofi) }
                } label: {
                    Text("Ko-fi")
                    Text("A one-off tip by card, PayPal or Apple Pay.")
                }
                LabeledContent {
                    Button("Sponsor…") { NSWorkspace.shared.open(Support.sponsors) }
                } label: {
                    Text("GitHub Sponsors")
                    Text("Monthly or one-time, for GitHub users.")
                }
                LabeledContent {
                    Button("Open GitHub…") { NSWorkspace.shared.open(Support.repository) }
                } label: {
                    Text("Star the project or report a problem")
                    Text("Free, and it helps too.")
                }
            }
        }
    }
}

private struct EngineSettings: View {
    @Environment(Engine.self) private var engine
    @AppStorage("autoUpdate") private var autoUpdate = true

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.lg) {
            SettingsGroup {
                ForEach(Component.allCases) { component in
                    LabeledContent {
                        Text(engine.versions[component] ?? "—")
                            .font(Look.Typography.monoCaption)
                            .foregroundStyle(Look.Colors.adaptiveMutedInk)
                            .textSelection(.enabled)
                    } label: {
                        Text(component.displayName)
                        Text(component.role)
                    }
                }
                Button("Show in Finder") {
                    NSWorkspace.shared.activateFileViewerSelecting([engine.binDir])
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            SettingsGroup("Reel") {
                UpdateSettings()
            }

            SettingsGroup("Download Tools") {
                Toggle(isOn: $autoUpdate) {
                    Text("Keep tools up to date automatically")
                    Text("Checks yt-dlp and gallery-dl daily and the other tools monthly. Sites change often, so this keeps downloads working.")
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: Look.Spacing.sm) {
                    if engine.isUpdating {
                        ProgressView().controlSize(.small)
                        Text("Checking…")
                            .font(Look.Typography.caption)
                            .foregroundStyle(Look.Colors.adaptiveMutedInk)
                    } else if let message = engine.updateMessage {
                        Text(message)
                            .font(Look.Typography.caption)
                            .foregroundStyle(Look.Colors.adaptiveMutedInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    HStack(spacing: Look.Spacing.sm) {
                        Button("Reinstall All") {
                            Task { await engine.reinstallAll() }
                        }
                        Button("Update Now") {
                            Task { await engine.updateTools() }
                        }
                        .disabled(engine.isUpdating)
                    }
                    .layoutPriority(1)
                }
            }
        }
        .task { await engine.refreshVersions() }
    }
}
