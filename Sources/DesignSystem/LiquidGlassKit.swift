import SwiftUI

// MARK: - iOS 26 / 27 Native Liquid Glass Container

public struct SeragGlassContainer<Content: View>: View {
    private let spacing: CGFloat?
    private let content: Content

    public init(spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
    }
}

// MARK: - Liquid Glass Card Modifier

public struct SeragGlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let cornerRadius: CGFloat
    public let interactive: Bool

    public func body(content: Content) -> some View {
        let palette = SeragPalette.resolve(for: colorScheme)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    interactive
                        ? .regular.tint(palette.glassTint).interactive()
                        : .regular.tint(palette.glassTint),
                    in: shape
                )
                .overlay(shape.strokeBorder(palette.hairline, lineWidth: 0.75))
        } else {
            content
                .background {
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay(shape.fill(palette.glassTint))
                }
                .clipShape(shape)
                .overlay(shape.strokeBorder(palette.specularRimGradient, lineWidth: 1))
                .shadow(
                    color: palette.shadowColor,
                    radius: palette.isDark ? 16 : 12,
                    x: 0,
                    y: palette.isDark ? 8 : 5
                )
        }
    }
}

// MARK: - Liquid Glass Pill Modifier

public struct SeragGlassPillModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let isSelected: Bool

    public func body(content: Content) -> some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    isSelected
                        ? .regular.tint(palette.glassSelectedTint).interactive()
                        : .regular.interactive(),
                    in: Capsule()
                )
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? palette.gold.opacity(0.70) : palette.hairline,
                        lineWidth: isSelected ? 1.15 : 0.75
                    )
                )
        } else {
            content
                .background {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule().fill(isSelected ? palette.glassSelectedTint : palette.glassTint)
                        )
                }
                .clipShape(Capsule())
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? AnyShapeStyle(palette.goldGradient) : AnyShapeStyle(palette.specularRimGradient),
                        lineWidth: isSelected ? 1.2 : 0.9
                    )
                )
                .shadow(
                    color: isSelected ? palette.gold.opacity(0.20) : palette.shadowColor.opacity(0.45),
                    radius: isSelected ? 10 : 6,
                    x: 0,
                    y: 4
                )
        }
    }
}

public extension View {
    func seragGlassCard(cornerRadius: CGFloat = SeragRadius.lg, interactive: Bool = false) -> some View {
        modifier(SeragGlassCardModifier(cornerRadius: cornerRadius, interactive: interactive))
    }

    func seragGlassPill(isSelected: Bool = false) -> some View {
        modifier(SeragGlassPillModifier(isSelected: isSelected))
    }
}

// MARK: - Ambient Islamic Star Backdrop

public struct SeragAmbientBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drift = false

    public init() {}

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        GeometryReader { proxy in
            let size = proxy.size
            let maxDim = max(size.width, size.height)

            ZStack {
                LinearGradient(
                    colors: palette.isDark
                        ? [Color(hex: "#140B06"), palette.canvas, palette.secondarySurface]
                        : [Color(hex: "#FDFBF6"), palette.canvas, palette.secondarySurface],
                    startPoint: .top,
                    endPoint: .bottom
                )

                RadialGradient(
                    colors: [
                        palette.gold.opacity(palette.isDark ? 0.22 : 0.16),
                        palette.gold.opacity(palette.isDark ? 0.06 : 0.04),
                        .clear
                    ],
                    center: .center,
                    startRadius: 12,
                    endRadius: maxDim * 0.56
                )
                .frame(width: maxDim * 1.1, height: maxDim * 1.1)
                .offset(x: size.width * (drift ? 0.28 : 0.36), y: -size.height * (drift ? 0.28 : 0.34))

                RadialGradient(
                    colors: [
                        palette.emerald.opacity(palette.isDark ? 0.16 : 0.09),
                        palette.emerald.opacity(0.03),
                        .clear
                    ],
                    center: .center,
                    startRadius: 10,
                    endRadius: maxDim * 0.52
                )
                .frame(width: maxDim, height: maxDim)
                .offset(x: -size.width * (drift ? 0.30 : 0.38), y: size.height * (drift ? 0.34 : 0.40))

                IslamicGeometricPatternCanvas(
                    strokeColor: palette.patternInk.opacity(palette.isDark ? 0.09 : 0.11)
                )
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .black, location: 0.0),
                            .init(color: .black.opacity(0.55), location: 0.40),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }
}

private struct IslamicGeometricPatternCanvas: View {
    let strokeColor: Color
    private let tileSize: CGFloat = 96

    var body: some View {
        Canvas(opaque: false, colorMode: .linear, rendersAsynchronously: true) { context, size in
            let cols = Int(ceil(size.width / tileSize)) + 1
            let rows = Int(ceil(size.height / tileSize)) + 1
            let radius = tileSize * 0.30
            let stroke = StrokeStyle(lineWidth: 0.8, lineCap: .round, lineJoin: .round)

            var path = Path()
            for row in 0..<rows {
                for col in 0..<cols {
                    let cx = CGFloat(col) * tileSize + (row.isMultiple(of: 2) ? 0 : tileSize * 0.5)
                    let cy = CGFloat(row) * tileSize
                    let center = CGPoint(x: cx, y: cy)
                    addSquare(to: &path, center: center, half: radius, angle: 0)
                    addSquare(to: &path, center: center, half: radius, angle: .pi / 4)
                    let inner = radius * 0.34
                    path.addEllipse(in: CGRect(x: cx - inner, y: cy - inner, width: inner * 2, height: inner * 2))
                }
            }
            context.stroke(path, with: .color(strokeColor), style: stroke)
        }
    }

    private func addSquare(to path: inout Path, center: CGPoint, half: CGFloat, angle: CGFloat) {
        let pts = [
            CGPoint(x: -half, y: -half),
            CGPoint(x: half, y: -half),
            CGPoint(x: half, y: half),
            CGPoint(x: -half, y: half)
        ]
        let c = cos(angle), s = sin(angle)
        let rotated = pts.map { CGPoint(x: center.x + $0.x * c - $0.y * s, y: center.y + $0.x * s + $0.y * c) }
        guard let first = rotated.first else { return }
        path.move(to: first)
        for p in rotated.dropFirst() { path.addLine(to: p) }
        path.closeSubpath()
    }
}

// MARK: - Section Header & Shimmer

public struct SeragSectionHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    public let title: String
    public let subtitle: String?
    public let icon: String?
    public let actionTitle: String?
    public let action: (@MainActor () -> Void)?

    public init(
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        actionTitle: String? = nil,
        action: (@MainActor () -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)

        HStack(spacing: 12) {
            if let icon {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(palette.gold.opacity(0.16))
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(palette.goldGradient)
                }
                .frame(width: 36, height: 36)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(SeragFont.title(19))
                    .foregroundStyle(palette.primaryText)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(SeragFont.caption(12))
                        .foregroundStyle(palette.mutedText)
                }
            }

            Spacer(minLength: 8)

            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: 4) {
                        Text(actionTitle)
                            .font(SeragFont.callout(12))
                        Image(systemName: "chevron.forward")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(palette.isDark ? palette.softGold : palette.warmBronze)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .seragGlassPill(isSelected: false)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

public struct SeragShimmerView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: CGFloat = -1

    public init() {}

    public var body: some View {
        let palette = SeragPalette.resolve(for: colorScheme)
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(palette.glassTint)
            .overlay(
                LinearGradient(
                    colors: [.clear, palette.gold.opacity(0.22), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase * 220)
            )
            .clipped()
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}
