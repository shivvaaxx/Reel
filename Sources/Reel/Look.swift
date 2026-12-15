import AppKit
import SwiftUI

/// Reel's look: one matte canvas, glass sheets floating on it, quiet tiles inside them.
/// Shared colors, spacing, and surfaces for Reel.
enum Look {
    enum Colors {
        private static func color(_ hex: UInt, opacity: Double = 1) -> Color {
            Color(.sRGB, red: Double((hex >> 16) & 255) / 255,
                  green: Double((hex >> 8) & 255) / 255,
                  blue: Double(hex & 255) / 255, opacity: opacity)
        }

        static func canvas(dark: Bool) -> Color { color(dark ? 0x18181A : 0xECE5D6) }
        static func elevated(dark: Bool) -> Color { color(dark ? 0x202023 : 0xE3DBC9) }
        static func ink(dark: Bool) -> Color { color(dark ? 0xECE5D6 : 0x18181A) }
        static func mutedInk(dark: Bool, increasedContrast: Bool = false) -> Color {
            color(increasedContrast ? (dark ? 0xD4CEC1 : 0x35332F) : (dark ? 0xB9B3A6 : 0x4C4A45))
        }
        static func accentText(dark: Bool) -> Color { color(dark ? 0xFF695B : 0xB51A0D) }
        static func field(dark: Bool) -> Color {
            color(dark ? 0x000000 : 0xF6F1E5, opacity: dark ? 0.24 : 0.78)
        }
        /// Subtle warm tile wash.
        static func wash(dark: Bool) -> Color {
            color(dark ? 0xECE5D6 : 0x3C2D14, opacity: dark ? 0.055 : 0.065)
        }
        /// Quiet tile fill: the same warm wash.
        static func tile(dark: Bool) -> Color { wash(dark: dark) }
        /// Unselected chip fill and hover or press lift.
        static func chipHover(dark: Bool) -> Color {
            color(dark ? 0xECE5D6 : 0x000000, opacity: dark ? 0.12 : 0.09)
        }
        /// Glass sheet tint over a thin material.
        static func panelFill(dark: Bool) -> Color {
            color(dark ? 0x242427 : 0xF6F1E5, opacity: dark ? 0.81 : 0.85)
        }
        /// Outline for fields and increased-contrast tiles.
        static func line(dark: Bool, increasedContrast: Bool = false) -> Color {
            color(dark ? 0xECE5D6 : 0x000000, opacity: increasedContrast ? 0.55 : 0.09)
        }
        /// Outer hairline edge on glass chrome.
        static func glassEdge(dark: Bool, increasedContrast: Bool = false) -> Color {
            if increasedContrast { return line(dark: dark, increasedContrast: true) }
            return color(dark ? 0xECE5D6 : 0x494136, opacity: dark ? 0.16 : 0.21)
        }
        /// Selected segment: the inverted ink and canvas.
        static func selBg(dark: Bool) -> Color { ink(dark: dark) }
        static func selInk(dark: Bool) -> Color { canvas(dark: dark) }
        private static func adaptive(light: UInt, dark: UInt, lightOpacity: CGFloat = 1, darkOpacity: CGFloat = 1) -> Color {
            Color(nsColor: NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                let hex = isDark ? dark : light
                return NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
                               green: CGFloat((hex >> 8) & 255) / 255,
                               blue: CGFloat(hex & 255) / 255, alpha: isDark ? darkOpacity : lightOpacity)
            })
        }
        static let adaptiveInk = adaptive(light: 0x18181A, dark: 0xECE5D6)
        static let adaptiveAccentText = adaptive(light: 0xB51A0D, dark: 0xFF695B)
        static let adaptiveWarning = adaptive(light: 0x7A4B00, dark: 0xE8A33D)
        private static func adaptiveContrast(_ value: @escaping (Bool, Bool) -> NSColor) -> Color {
            Color(nsColor: NSColor(name: nil) { appearance in
                let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                let match = appearance.bestMatch(from: [.accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua, .aqua, .darkAqua])
                let highContrast = match == .accessibilityHighContrastAqua || match == .accessibilityHighContrastDarkAqua
                return value(dark, highContrast)
            })
        }
        static let adaptiveMutedInk = adaptiveContrast { dark, highContrast in
            NSColor(mutedInk(dark: dark, increasedContrast: highContrast))
        }
        static let adaptiveChipHover = adaptiveContrast { dark, _ in NSColor(chipHover(dark: dark)) }
        static let adaptiveChip = adaptiveContrast { dark, highContrast in
            let hex: UInt = dark ? 0xECE5D6 : 0x000000
            return NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255,
                           alpha: highContrast ? (dark ? 0.16 : 0.12) : (dark ? 0.07 : 0.05))
        }
        static let accent = color(0xF2301F)
        static let accentFill = color(0xC41D0F)
        static let onAccent = Color.white
        static func glassTint(dark: Bool) -> Color { canvas(dark: dark).opacity(0.5) }
        /// The canvas as an AppKit colour that follows the system appearance.
        static func platformCanvas(opacity: CGFloat = 1) -> NSColor {
            NSColor(name: nil) { appearance in
                let hex: UInt = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? 0x18181A : 0xECE5D6
                return NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
                               green: CGFloat((hex >> 8) & 255) / 255,
                               blue: CGFloat(hex & 255) / 255, alpha: opacity)
            }
        }
        static func glassBase(dark: Bool) -> Color { canvas(dark: dark).opacity(0.6) }

        /// Tile edge only; never a divider inside a sheet.
        static let hairline = Color.primary.opacity(0.07)
        static let cardFill = Color.primary.opacity(0.04)
        static let chipFill = Color.primary.opacity(0.05)
        static let chipHoverFill = Color.primary.opacity(0.10)
    }

    enum Spacing {
        static let px1: CGFloat = 1
        static let px2: CGFloat = 2
        static let hair: CGFloat = 3
        static let xs: CGFloat = 4
        static let px5: CGFloat = 5
        static let xsPlus: CGFloat = 6
        static let sm: CGFloat = 8
        static let smPlus: CGFloat = 10
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        /// Between the window edge and the glass sheets.
        static let canvas: CGFloat = 28
        static let deviceEdge: CGFloat = 24
        static let regularSide: CGFloat = 36
    }

    enum Radius {
        static let chip: CGFloat = 8
        static let field: CGFloat = 11
        static let card: CGFloat = 14
        /// A quiet tile inside a sheet.
        static let tile: CGFloat = 16
        static let sheet: CGFloat = 22
        static let bar: CGFloat = 26
    }

    enum Typography {
        static let display = Font.system(.largeTitle, design: .serif)
        static let title = Font.title2.bold()
        static let titleSmall = Font.title3.bold()
        static let panelTitle = Font.title3.weight(.semibold)
        static let headline = Font.headline
        static let body = Font.body
        static let label = Font.body.weight(.medium)
        static let callout = Font.callout
        static let caption = Font.caption
        static let monoCaption = Font.caption.monospacedDigit()
        static let code = Font.system(.callout, design: .monospaced)
    }
}

extension View {
    /// The matte canvas under the whole window, toolbar included.
    func deskBackground() -> some View {
        background(CanvasFill().ignoresSafeArea())
    }

    /// A glass sheet on the canvas: an ultra-thin material under the panel tint, with a lit hairline edge.
    func glassSheet(cornerRadius: CGFloat = Look.Radius.sheet) -> some View {
        modifier(SheetGlass(cornerRadius: cornerRadius))
    }

    /// A glass pill on the canvas, for floating controls: plain Liquid Glass that refracts the canvas.
    func glassPill() -> some View {
        modifier(PillGlass())
    }

    /// A quiet tile inside a sheet: a warm borderless lift, outlined only for a warning or increased contrast.
    func quietCard(cornerRadius: CGFloat = Look.Radius.tile, outline: Color? = nil) -> some View {
        modifier(QuietCard(cornerRadius: cornerRadius, outline: outline))
    }

    /// No toolbar backdrop: toolbar controls sit straight on the canvas.
    func clearToolbar() -> some View {
        toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
    }
}

private struct QuietCard: ViewModifier {
    let cornerRadius: CGFloat
    let outline: Color?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        let dark = scheme == .dark
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content.background(Look.Colors.tile(dark: dark), in: shape)
            .overlay {
                if outline != nil || contrast == .increased {
                    shape.strokeBorder(outline ?? Look.Colors.line(dark: dark, increasedContrast: true), lineWidth: 1)
                        .allowsHitTesting(false)
                }
            }
    }
}

private struct SheetGlass: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let dark = scheme == .dark
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency {
            content
                .background(Look.Colors.elevated(dark: dark), in: shape)
                .overlay(shape.strokeBorder(Look.Colors.glassEdge(dark: dark, increasedContrast: true), lineWidth: 1).allowsHitTesting(false))
        } else {
            content
                .clipShape(shape)
                .background { shape.fill(.ultraThinMaterial).overlay(shape.fill(Look.Colors.panelFill(dark: dark))) }
                .overlay(shape.strokeBorder(Look.Colors.glassEdge(dark: dark, increasedContrast: contrast == .increased), lineWidth: 1).allowsHitTesting(false))
        }
    }
}

private struct PillGlass: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let shape = Capsule(style: .continuous)
        if reduceTransparency {
            content
                .background(Look.Colors.elevated(dark: scheme == .dark), in: shape)
                .overlay(shape.strokeBorder(Look.Colors.glassEdge(dark: scheme == .dark, increasedContrast: true), lineWidth: 1).allowsHitTesting(false))
        } else {
            content.glassEffect(.regular, in: shape)
        }
    }
}

struct ReelLinkField<Trailing: View>: View {
    let placeholder: String
    let symbol: String
    @Binding var text: String
    var focus: FocusState<Bool>.Binding? = nil
    let onSubmit: () -> Void
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: Look.Spacing.sm) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Look.Colors.adaptiveMutedInk)
            if let focus {
                field.focused(focus)
            } else {
                field
            }
            trailing()
        }
        .padding(.horizontal, Look.Spacing.xl)
        .padding(.vertical, Look.Spacing.md + Look.Spacing.hair)
        .background(Look.Colors.field(dark: scheme == .dark), in: Capsule())
        .reelGlassPill()
    }

    private var field: some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.plain)
            .font(.title3)
            .onSubmit(onSubmit)
    }
}

private struct CanvasFill: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View { Look.Colors.canvas(dark: scheme == .dark) }
}

/// A quiet chip button inside a sheet: a faint face that lifts on hover, the accent only when selected.
struct QuietChipStyle: ButtonStyle {
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        Chip(configuration: configuration, isSelected: isSelected)
    }

    private struct Chip: View {
        let configuration: Configuration
        let isSelected: Bool
        @State private var hovering = false
        @Environment(\.isEnabled) private var isEnabled

        @Environment(\.colorScheme) private var scheme

        var body: some View {
            let dark = scheme == .dark
            let shape = Capsule(style: .continuous)
            let lifted = hovering || configuration.isPressed
            configuration.label
                .font(Look.Typography.label.weight(isSelected ? .semibold : .regular))
                .lineLimit(1)
                .padding(.horizontal, Look.Spacing.md)
                .frame(minHeight: 30)
                .foregroundStyle(isSelected ? Look.Colors.selInk(dark: dark) : Look.Colors.ink(dark: dark))
                .background(isSelected ? AnyShapeStyle(Look.Colors.selBg(dark: dark))
                            : AnyShapeStyle(lifted ? Look.Colors.adaptiveChipHover : Look.Colors.adaptiveChip), in: shape)
                .opacity(isEnabled ? 1 : 0.45)
                .contentShape(shape)
                .onHover { hovering = $0 }
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}

extension ButtonStyle where Self == QuietChipStyle {
    static var quietChip: QuietChipStyle { QuietChipStyle() }
    static func quietChip(selected: Bool) -> QuietChipStyle { QuietChipStyle(isSelected: selected) }
}


extension View {
    /// A material face with a specular rim and a two-point sidewall.
    func temperedSheet<S: InsettableShape>(in shape: S, tint: Color? = nil) -> some View {
        background {
            shape.fill(.regularMaterial)
                .overlay { shape.fill(tint ?? .clear) }
                .overlay {
                    shape.strokeBorder(
                        .linearGradient(colors: [.white.opacity(0.72), .white.opacity(0.12)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
                }
                .background {
                    shape.fill(tint ?? .black)
                        .overlay { shape.fill(.black.opacity(0.23)) }
                        .opacity(tint == nil ? 0.23 : 1)
                        .shadow(color: .black.opacity(0.23), radius: 3, y: 2)
                        .offset(y: 2)
                        .mask {
                            Rectangle().padding(-8)
                                .overlay { shape.blendMode(.destinationOut) }
                                .compositingGroup()
                        }
                }
                .allowsHitTesting(false)
        }
    }

    func reelAccentPill() -> some View { temperedSheet(in: Capsule(), tint: Look.Colors.accentFill) }
    func reelGlassCard() -> some View {
        temperedSheet(in: RoundedRectangle(cornerRadius: Look.Radius.card, style: .continuous))
    }
    func reelGlassPill() -> some View { temperedSheet(in: Capsule()) }
    func reelGlassField() -> some View {
        textFieldStyle(.plain)
            .padding(.horizontal, Look.Spacing.md + Look.Spacing.px2)
            .frame(minHeight: Look.Sizing.control)
            .temperedSheet(in: Capsule())
    }
}

extension Look {
    enum Sizing {
        static let control: CGFloat = 38
        static let segment: CGFloat = 32
    }
}

struct ReelGlassButtonStyle: ButtonStyle {
    var prominent = false
    var selected = false
    init(prominent: Bool = false, selected: Bool = false) { self.prominent = prominent; self.selected = selected }
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var scheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Look.Typography.label)
            .foregroundStyle(selected ? Look.Colors.canvas(dark: scheme == .dark) : (prominent && isEnabled ? Look.Colors.onAccent : Look.Colors.ink(dark: scheme == .dark)))
            .lineLimit(1)
            .padding(.horizontal, Look.Spacing.md)
            .frame(minHeight: Look.Sizing.control)
            .temperedSheet(in: Capsule(), tint: selected ? Look.Colors.ink(dark: scheme == .dark) : (prominent && isEnabled ? Look.Colors.accentFill : nil))
            .contentShape(Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.5)
    }
}

extension ButtonStyle where Self == ReelGlassButtonStyle {
    static var reelGlass: ReelGlassButtonStyle { ReelGlassButtonStyle() }
    static func reelGlass(prominent: Bool) -> ReelGlassButtonStyle { ReelGlassButtonStyle(prominent: prominent) }
    static func reelGlass(selected: Bool) -> ReelGlassButtonStyle { ReelGlassButtonStyle(selected: selected) }
}

/// A segmented glass control with an accessible selected state.
struct ReelNavPill<Item: Hashable>: View {
    struct Entry {
        let item: Item
        let title: String
        var count: Int = 0
    }
    let entries: [Entry]
    @Binding var selection: Item
    let label: String
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var thumb

    init(_ entries: [Entry], selection: Binding<Item>, label: String) {
        self.entries = entries
        self._selection = selection
        self.label = label
    }

    var body: some View {
        HStack(spacing: Look.Spacing.hair) {
            ForEach(entries, id: \.item) { entry in
                let selected = selection == entry.item
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.78)) {
                        selection = entry.item
                    }
                } label: {
                    HStack(spacing: Look.Spacing.xs) {
                        Text(entry.title)
                        if entry.count > 0 {
                            Text("\(entry.count)")
                                .font(.caption2.monospacedDigit().weight(.semibold))
                                .foregroundStyle(Look.Colors.onAccent)
                                .padding(.horizontal, Look.Spacing.xsPlus).padding(.vertical, Look.Spacing.px1)
                                .background(Look.Colors.accentFill, in: Capsule(style: .continuous))
                        }
                    }
                    .font(Look.Typography.callout.weight(selected ? .semibold : .regular))
                    .lineLimit(1)
                    .padding(.horizontal, Look.Spacing.md)
                    .frame(height: Look.Sizing.segment)
                    .background {
                        if selected {
                            let shape = Capsule(style: .continuous).fill(Look.Colors.selBg(dark: scheme == .dark))
                            if reduceMotion {
                                shape
                            } else {
                                shape.matchedGeometryEffect(id: "active", in: thumb)
                            }
                        }
                    }
                }
                .buttonStyle(ReelSegmentStyle(selected: selected))
                .accessibilityLabel(entry.count > 0 ? "\(entry.title), \(entry.count) \(entry.count == 1 ? "item" : "items")" : entry.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(Look.Spacing.hair)
        .glassPill()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

/// Segment face: selected text on the inverted thumb; an unselected segment lifts while pressed.
private struct ReelSegmentStyle: ButtonStyle {
    let selected: Bool
    @Environment(\.colorScheme) private var scheme

    func makeBody(configuration: Configuration) -> some View {
        let dark = scheme == .dark
        configuration.label
            .foregroundStyle(selected ? Look.Colors.selInk(dark: dark) : Look.Colors.ink(dark: dark))
            .background(!selected && configuration.isPressed ? Look.Colors.chipHover(dark: dark) : .clear,
                        in: Capsule(style: .continuous))
            .contentShape(Capsule(style: .continuous))
    }
}

private struct ReelPickerPopup {
    let anchor: Anchor<CGRect>
    let width: CGFloat
    let height: CGFloat
    let content: AnyView
    let dismiss: () -> Void
}

private struct ReelPickerPopupKey: PreferenceKey {
    static var defaultValue: ReelPickerPopup? { nil }
    static func reduce(value: inout ReelPickerPopup?, nextValue: () -> ReelPickerPopup?) {
        if let next = nextValue() { value = next }
    }
}

extension View {
    /// Mac: hosts the popup of every `ReelGlassPicker` below it. Put it on the sheet's root.
    func reelPickerHost() -> some View {
        overlayPreferenceValue(ReelPickerPopupKey.self) { popup in
            if let popup {
                GeometryReader { geometry in
                    let anchor = geometry[popup.anchor]
                    let inset = Look.Spacing.sm
                    let gap = Look.Spacing.xsPlus
                    let width = min(popup.width, max(1, geometry.size.width - 2 * inset))
                    let x = min(max(inset, anchor.minX), max(inset, geometry.size.width - width - inset))
                    let below = max(0, geometry.size.height - anchor.maxY - gap - inset)
                    let above = max(0, anchor.minY - gap - inset)
                    let opensAbove = below < popup.height && above > below
                    let height = max(1, min(popup.height, opensAbove ? above : below))
                    let y = opensAbove ? anchor.minY - height - gap : anchor.maxY + gap

                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture(perform: popup.dismiss)
                        .accessibilityHidden(true)
                    popup.content
                        .frame(width: width, height: height)
                        .reelGlassCard()
                        .transition(.opacity.combined(with: .offset(y: -Look.Spacing.xs)))
                        .offset(x: x, y: y)
                }
            }
        }
    }
}

struct ReelGlassMenuItem {
    let title: String
    var isSelected = false
    let action: () -> Void
}

struct ReelGlassMenu<LabelContent: View>: View {
    var heading: String? = nil
    let items: [ReelGlassMenuItem]
    @ViewBuilder let label: () -> LabelContent
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button { setOpen(!isOpen) } label: { label() }
            .buttonStyle(.plain)
            .anchorPreference(key: ReelPickerPopupKey.self, value: .bounds) { anchor in
                guard isOpen else { return nil }
                return ReelPickerPopup(anchor: anchor, width: 250,
                                       height: CGFloat(items.count) * 44 + (heading == nil ? 8 : 36),
                                       content: AnyView(options), dismiss: { setOpen(false) })
            }
    }

    private var options: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let heading {
                    Text(heading).font(.caption).foregroundStyle(Look.Colors.adaptiveMutedInk)
                        .padding(.horizontal, Look.Spacing.sm).padding(.top, Look.Spacing.sm)
                }
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    ReelMenuOption(title: item.title, isSelected: item.isSelected) {
                        setOpen(false)
                        item.action()
                    }
                }
            }
            .padding(Look.Spacing.xs)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onExitCommand { setOpen(false) }
    }

    private func setOpen(_ open: Bool) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { isOpen = open }
    }
}

struct ReelMenuOption: View {
    let title: String
    var symbol: String?
    var isSelected: Bool
    var rowHeight: CGFloat
    var symbolWidth: CGFloat
    let action: () -> Void

    init(title: String, symbol: String? = nil, isSelected: Bool,
         rowHeight: CGFloat = 44, symbolWidth: CGFloat = 18, action: @escaping () -> Void) {
        self.title = title
        self.symbol = symbol
        self.isSelected = isSelected
        self.rowHeight = rowHeight
        self.symbolWidth = symbolWidth
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: rowHeight == 32 ? Look.Spacing.xs : Look.Spacing.sm) {
                if let symbol { Image(systemName: symbol).frame(width: symbolWidth) }
                Text(title)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(rowHeight == 32 ? Look.Typography.callout : .caption.weight(.semibold))
                }
            }
            .font(Look.Typography.callout)
            .foregroundStyle(Look.Colors.adaptiveInk)
            .padding(.horizontal, Look.Spacing.sm)
            .frame(minHeight: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isSelected ? Look.Colors.adaptiveChip : .clear, in: Capsule())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Replacement choices expand in the form so there is room below the pill
/// even when the control starts near the bottom of a settings sheet.
struct ReelReplacementPicker<Value: Hashable>: View {
    let title: String
    let currentTitle: String
    @Binding var selection: Value
    let choices: [(value: Value, title: String, symbol: String?)]
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        title: String,
        currentTitle: String,
        selection: Binding<Value>,
        choices: [(value: Value, title: String, symbol: String?)]
    ) {
        self.title = title
        self.currentTitle = currentTitle
        self._selection = selection
        self.choices = choices
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Look.Spacing.xs) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { isOpen.toggle() }
            } label: {
                ReelPickerLabel(title: currentTitle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(currentTitle)

            if isOpen {
                ScrollView {
                    LazyVStack(spacing: Look.Spacing.px2) {
                        ForEach(choices, id: \.value) { choice in
                            ReelMenuOption(title: choice.title, symbol: choice.symbol, isSelected: selection == choice.value) {
                                selection = choice.value
                                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { isOpen = false }
                            }
                        }
                    }
                    .padding(Look.Spacing.xs)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: min(274, CGFloat(choices.count) * 46 + 10))
                .reelGlassCard()
                .transition(.opacity)
            }
        }
    }
}

struct ReelPickerLabel: View {
    let title: String

    init(title: String) { self.title = title }

    var body: some View {
        HStack(spacing: Look.Spacing.xs) {
            Text(title)
            Image(systemName: "chevron.down").font(.caption2)
        }
        .padding(.horizontal, Look.Spacing.md)
        .frame(minHeight: Look.Sizing.control)
        .reelGlassPill()
    }
}

/// A popup below the label; add `reelPickerHost()` above it.
struct ReelGlassPicker<Value: Hashable, LabelContent: View>: View {
    let title: String
    @Binding var selection: Value
    let choices: [(value: Value, title: String, symbol: String?)]
    var columnCount: Int?
    let label: () -> LabelContent
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        title: String,
        selection: Binding<Value>,
        choices: [(value: Value, title: String, symbol: String?)],
        columnCount: Int? = nil,
        @ViewBuilder label: @escaping () -> LabelContent
    ) {
        self.title = title
        self._selection = selection
        self.choices = choices
        self.columnCount = columnCount
        self.label = label
    }

    var body: some View {
        Button { setOpen(!isOpen) } label: { label() }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(choices.first { $0.value == selection }?.title ?? "")
            .anchorPreference(key: ReelPickerPopupKey.self, value: .bounds) { anchor in
                guard isOpen else { return nil }
                return ReelPickerPopup(anchor: anchor, width: columns == 1 ? 220 : 278,
                                          height: CGFloat((choices.count + columns - 1) / columns) * 37 + 11,
                                          content: AnyView(options), dismiss: { setOpen(false) })
            }
    }

    private var columns: Int { max(1, columnCount ?? (choices.count > 6 ? 2 : 1)) }

    private var options: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Look.Spacing.xsPlus), count: columns), spacing: Look.Spacing.px5) {
                ForEach(choices, id: \.value) { choice in
                    ReelMenuOption(title: choice.title, symbol: choice.symbol,
                                   isSelected: selection == choice.value, rowHeight: 32, symbolWidth: 16) {
                        selection = choice.value
                        setOpen(false)
                    }
                }
            }
            .padding(Look.Spacing.sm)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onExitCommand { setOpen(false) }
    }

    private func setOpen(_ open: Bool) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { isOpen = open }
    }

}

/// Label on the left (first line body, further lines a muted caption), switch on the right.
struct ReelSwitchToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Look.Spacing.md) {
            Group(subviews: configuration.label) { lines in
                VStack(alignment: .leading, spacing: Look.Spacing.px2) {
                    if let first = lines.first { first }
                    ForEach(lines.dropFirst()) { line in
                        line.font(.caption).foregroundStyle(Look.Colors.adaptiveMutedInk)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Toggle("", isOn: configuration.$isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
    }
}

/// Label (and optional caption lines) on the left, value or control pinned to the right.
struct ReelRowStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Look.Spacing.md) {
            Group(subviews: configuration.label) { lines in
                VStack(alignment: .leading, spacing: Look.Spacing.px2) {
                    if let first = lines.first { first }
                    ForEach(lines.dropFirst()) { line in
                        line.font(.caption).foregroundStyle(Look.Colors.adaptiveMutedInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            configuration.content.layoutPriority(1)
        }
    }
}
