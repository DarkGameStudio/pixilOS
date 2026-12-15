import SwiftUI
import PixelCore

struct DesktopView: View {
    @ObservedObject var bridge: KernelBridge
    @ObservedObject var zazen: ZazenEngine
    @ObservedObject var ambience: AmbienceEngine

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(bridge: bridge, ambience: ambience)
                .frame(width: 1024, height: 28)

            ZStack {
                WallpaperView()

                ForEach(bridge.windows, id: \.identifier) { win in
                    PixelWindowView(bridge: bridge, zazen: zazen, ambience: ambience, window: win)
                        .frame(width: CGFloat(win.width), height: CGFloat(win.height))
                        .position(
                            x: CGFloat(win.x) + CGFloat(win.width) / 2.0,
                            y: CGFloat(win.y) + CGFloat(win.height) / 2.0
                        )
                        .zIndex(Double(win.zOrder))
                }

                DockView(bridge: bridge)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 10)
                    .zIndex(100_000)
            }
            .frame(width: 1024, height: 652)
            .coordinateSpace(name: "desktop")
            .clipped()
        }
        .frame(width: 1024, height: 680)
    }
}

struct WallpaperView: View {
    var body: some View {
        Image(nsImage: PXArt.wallpaper())
            .interpolation(.none)
            .resizable()
            .frame(width: 1024, height: 652)
            .clipped()
            .overlay(
                LinearGradient(
                    colors: [Color.black.opacity(0.10), Color.clear, Color.black.opacity(0.24)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .allowsHitTesting(false)
    }
}

struct TopBarView: View {
    @ObservedObject var bridge: KernelBridge
    @ObservedObject var ambience: AmbienceEngine

    var body: some View {
        HStack(spacing: 10) {
            // Left inset leaves room for the native window traffic lights.
            HStack(spacing: 6) {
                PixelIcon(name: "zazen", size: 16)
                Text("像素禅 OS")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(Zen.paper)
            }

            Rectangle()
                .fill(Zen.gold.opacity(0.5))
                .frame(width: 1, height: 12)

            menuButton("日课") { bridge.open("karma") }
            menuButton("经藏") { bridge.open("sutra") }
            menuButton("关于") { bridge.open("about") }

            ambienceChip

            Spacer()

            Button {
                bridge.open("karma")
            } label: {
                HStack(spacing: 5) {
                    Text("功德")
                        .font(.pixel(10, weight: .semibold))
                        .foregroundColor(Zen.goldLight.opacity(0.85))
                    Text("\(bridge.merit)")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(Zen.goldLight)
                        .monospacedDigit()
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(Rectangle().fill(Color(hex: 0x2C261F)))
                .overlay(Rectangle().stroke(Zen.gold.opacity(0.45), lineWidth: 1))
            }
            .buttonStyle(.plain)

            Text("相续 \(bridge.streakDays) 日")
                .font(.pixel(11, weight: .semibold))
                .foregroundColor(Zen.paper.opacity(0.75))

            Rectangle()
                .fill(Zen.gold.opacity(0.5))
                .frame(width: 1, height: 12)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(spacing: 8) {
                    Text(ZenClock.date(context.date))
                        .font(.pixel(11, weight: .medium))
                        .foregroundColor(Zen.paper.opacity(0.7))
                    Text(ZenClock.time(context.date))
                        .font(.pixel(12, weight: .bold))
                        .foregroundColor(Zen.paper)
                        .monospacedDigit()
                }
            }
        }
        .padding(.leading, 86)
        .padding(.trailing, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Zen.ink)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Zen.gold.opacity(0.6)).frame(height: 1)
        }
    }

    /// Cycles the ambience BGM: off -> rain (white noise) -> stream (brown noise) -> off.
    private var ambienceChip: some View {
        Button {
            ambience.toggle()
        } label: {
            HStack(spacing: 5) {
                Text(ambience.mode == .off ? "环境音" : ambience.mode.label)
                    .font(.pixel(10, weight: .semibold))
                    .foregroundColor(ambience.mode == .off ? Zen.paper.opacity(0.7) : Zen.goldLight)
                Circle()
                    .fill(ambience.mode == .off ? Zen.paper.opacity(0.3) : Zen.gold)
                    .frame(width: 6, height: 6)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Rectangle().fill(Color(hex: 0x2C261F)))
            .overlay(Rectangle().stroke(ambience.mode == .off ? Zen.paper.opacity(0.18) : Zen.gold.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .help(ambience.mode == .off ? "环境音 BGM：循环白噪声与溪声" : ambience.mode.note)
    }

    private func menuButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.pixel(11, weight: .semibold))
                .foregroundColor(Zen.paper.opacity(0.85))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
        }
        .buttonStyle(.plain)
    }
}

struct DockView: View {
    @ObservedObject var bridge: KernelBridge
    @State private var hovered: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            ForEach(bridge.processes, id: \.identifier) { proc in
                DockItemView(
                    process: proc,
                    running: bridge.isRunning(proc.identifier),
                    hovered: hovered == proc.identifier,
                    action: { bridge.open(proc.identifier) }
                )
                .onHover { over in
                    if over {
                        hovered = proc.identifier
                    } else if hovered == proc.identifier {
                        hovered = nil
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 7)
        .padding(.bottom, 6)
        .background(Rectangle().fill(Color(hex: 0x1F1A16, opacity: 0.92)))
        .overlay(Rectangle().stroke(Zen.gold.opacity(0.55), lineWidth: 1))
        .background(Rectangle().fill(Color.black.opacity(0.35)).offset(x: 4, y: 4))
    }
}

struct DockItemView: View {
    let process: PXProcess
    let running: Bool
    let hovered: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                PixelIcon(name: process.iconName, size: 44)
                    .padding(3)
                    .background(Rectangle().fill(hovered ? Zen.gold.opacity(0.22) : Color.clear))
                    .overlay(Rectangle().stroke(hovered ? Zen.gold.opacity(0.7) : Color.clear, lineWidth: 1))
                Rectangle()
                    .fill(running ? Zen.gold : Color.clear)
                    .frame(width: 5, height: 3)
            }
            .frame(width: 54, height: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) {
            if hovered {
                VStack(spacing: 2) {
                    Text(process.name)
                        .font(.pixel(11, weight: .bold))
                        .foregroundColor(Zen.paper)
                    Text(process.tagline)
                        .font(.pixel(9, weight: .medium))
                        .foregroundColor(Zen.paper.opacity(0.7))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Rectangle().fill(Zen.ink))
                .overlay(Rectangle().stroke(Zen.gold.opacity(0.55), lineWidth: 1))
                .fixedSize()
                .offset(y: -38)
                .allowsHitTesting(false)
            }
        }
    }
}
