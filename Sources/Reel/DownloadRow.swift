import AppKit
import SwiftUI

struct DownloadRow: View {
    @Environment(DownloadQueue.self) private var queue
    let job: DownloadJob
    @State private var showingLog = false
    @State private var showingCountries = false

    var body: some View {
        HStack(spacing: Look.Spacing.md) {
            Thumbnail(url: job.thumbnail, width: 104, placeholder: job.kind == .gallery ? "photo.on.rectangle" : "play.rectangle")
                .overlay {
                    if job.status == .finished && job.kind == .video {
                        Image(systemName: "play.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                            .opacity(0.9)
                    }
                }

            VStack(alignment: .leading, spacing: Look.Spacing.px5) {
                Text(job.title)
                    .font(Look.Typography.label)
                    .lineLimit(1)

                if job.showsProgressBar {
                    if let value = job.barValue {
                        ProgressView(value: value).progressViewStyle(.linear)
                    } else {
                        ProgressView().progressViewStyle(.linear)
                    }
                }

                HStack(spacing: Look.Spacing.xsPlus) {
                    Text(job.statusLine)
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(job.isFailed ? AnyShapeStyle(Look.Colors.adaptiveAccentText) : AnyShapeStyle(Look.Colors.adaptiveMutedInk))
                        .lineLimit(2)
                        .contentTransition(.numericText())
                    if let countries = job.availableIn, countries.count > 4 {
                        Button("All \(countries.count) Countries…") { showingCountries = true }
                            .buttonStyle(.link)
                            .font(.callout)
                            .popover(isPresented: $showingCountries) { CountryList(countries: countries) }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            JobControls(job: job, size: .title2)
        }
        .padding(Look.Spacing.sm)
        .quietCard()
        .contentShape(.rect)
        .onTapGesture(count: 2) { job.open() }
        .contextMenu { JobMenu(job: job, showingLog: $showingLog) }
        .popover(isPresented: $showingLog) { LogView(lines: job.log) }
    }
}

/// Pause / resume / cancel / retry / reveal buttons for a job.
struct JobControls: View {
    @Environment(DownloadQueue.self) private var queue
    let job: DownloadJob
    var size: Font = .title2

    var body: some View {
        HStack(spacing: Look.Spacing.xsPlus) {
            switch job.status {
            case .resolving:
                button("xmark", help: "Cancel") { queue.cancel(job) }
            case .queued, .starting, .downloading:
                if job.kind == .video {
                    button("pause", help: "Pause") { queue.pause(job) }
                        .disabled(!job.canPause)
                }
                button("xmark", help: "Cancel") { queue.cancel(job) }
            case .processing:
                button("xmark", help: "Cancel") { queue.cancel(job) }
            case .paused:
                button("arrow.down", help: "Resume") { queue.resume(job) }
                button("xmark", help: "Cancel") { queue.cancel(job) }
            case .finished:
                button("magnifyingglass", help: "Show in Finder") { job.reveal() }
            case .alreadyDownloaded:
                button("arrow.down", help: "Download Again") { queue.retry(job) }
                button("magnifyingglass", help: "Show in Finder") { job.reveal() }
            case .failed, .cancelled:
                button("arrow.clockwise", help: "Try Again") { queue.retry(job) }
                button("minus", help: "Remove") { withAnimation { queue.remove(job) } }
            }
        }
    }

    private func button(_ symbol: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(size)
                .symbolRenderingMode(.hierarchical)
        }
        .buttonStyle(.reelGlass)
        .help(help)
    }
}

struct JobMenu: View {
    @Environment(DownloadQueue.self) private var queue
    let job: DownloadJob
    @Binding var showingLog: Bool

    var body: some View {
        if job.status == .finished || job.status == .alreadyDownloaded {
            Button("Open") { job.open() }
            Button("Show in Finder") { job.reveal() }
        }
        Button("Copy Link") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(job.link, forType: .string)
        }
        Button("Show Log") { showingLog = true }
            .disabled(job.log.isEmpty)
        if job.isFinishedOrStopped {
            Button("Download Again") { queue.retry(job) }
        }
        Button("Remove from List", role: .destructive) { withAnimation { queue.remove(job) } }
    }
}

/// Where a geo-blocked video can be watched, from the site's own list.
struct CountryList: View {
    let countries: [String]
    @State private var search = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.sm) {
            Label("Available in \(countries.count) countries", systemImage: "globe")
                .font(.headline)
            TextField("Search", text: $search)
                .reelGlassField()
            let matches = countries.filter { search.isEmpty || $0.localizedCaseInsensitiveContains(search) }
            if matches.isEmpty && !search.isEmpty {
                VStack(spacing: Look.Spacing.sm) {
                    Text("No matching countries")
                    Button("Clear Search") { search = "" }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(matches, id: \.self) { Text($0) }
                    .listStyle(.plain)
            }
            Text("Use a VPN located in one of these countries, or set a proxy in Settings › Downloads, then try again.")
                .font(.caption)
                .foregroundStyle(Look.Colors.adaptiveMutedInk)
        }
        .padding(Look.Spacing.md)
        .frame(width: 300, height: 380)
        .foregroundStyle(Look.Colors.adaptiveInk)
        .temperedSheet(in: RoundedRectangle(cornerRadius: Look.Radius.sheet, style: .continuous))
    }
}

struct LogView: View {
    let lines: [String]

    var body: some View {
        ScrollView {
            Text(lines.filter { !$0.hasPrefix("@@") }.joined(separator: "\n"))
                .font(.caption.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Look.Spacing.md)
        }
        .frame(width: 520, height: 300)
        .foregroundStyle(Look.Colors.adaptiveInk)
        .temperedSheet(in: RoundedRectangle(cornerRadius: Look.Radius.sheet, style: .continuous))
    }
}
