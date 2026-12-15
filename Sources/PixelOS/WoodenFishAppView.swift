import Foundation
import SwiftUI
import PixelCore

struct WoodenFishAppView: View {
    @ObservedObject var bridge: KernelBridge
    @State private var pops: [MeritPop] = []

    private struct MeritPop: Identifiable {
        let id = UUID()
        let xOffset: CGFloat
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("木鱼")
                .font(.zen(18, weight: .bold))
                .foregroundColor(Zen.ink)
                .padding(.top, 14)
            Text("轻敲木鱼 · 敲醒梦中人")
                .font(.pixel(10, weight: .medium))
                .foregroundColor(Zen.ink.opacity(0.55))
                .padding(.top, 4)

            ZStack {
                Circle()
                    .fill(Color(hex: 0xE8D9B8))
                    .frame(width: 190, height: 190)
                    .overlay(Circle().stroke(Zen.ink.opacity(0.15), lineWidth: 2))

                ForEach(pops) { pop in
                    FloatingMeritView()
                        .offset(x: pop.xOffset, y: -30)
                }

                Button {
                    tapFish()
                } label: {
                    PixelIcon(name: "fish", size: 136)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableFishStyle())
            }
            .frame(height: 224)
            .padding(.top, 2)

            HStack(spacing: 8) {
                PixelStatTile(label: "今日", value: "\(bridge.store.todayBellCount)", accent: Zen.vermilion)
                PixelStatTile(label: "累计", value: "\(bridge.store.bellCount)", accent: Zen.gold)
                PixelStatTile(label: "功德", value: "\(bridge.merit)", accent: Zen.jade)
            }
            .padding(.horizontal, 14)

            Spacer(minLength: 6)

            HStack(spacing: 10) {
                Button("听一声钟") {
                    bridge.chime.playBell()
                }
                .buttonStyle(PixelButtonStyle(
                    fill: Zen.paperDim,
                    text: Zen.ink,
                    border: Zen.ink,
                    horizontal: 12,
                    vertical: 6,
                    font: .pixel(11, weight: .bold)
                ))

                Text("每敲一次，功德 +1")
                    .font(.pixel(10, weight: .medium))
                    .foregroundColor(Zen.ink.opacity(0.55))
            }
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Zen.paper)
    }

    private func tapFish() {
        bridge.recordBell()
        bridge.chime.playWoodenFish()
        let pop = MeritPop(xOffset: CGFloat.random(in: -56...56))
        pops.append(pop)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            pops.removeAll { $0.id == pop.id }
        }
    }
}

struct FloatingMeritView: View {
    @State private var animate = false

    var body: some View {
        Text("功德 +1")
            .font(.pixel(12, weight: .heavy))
            .foregroundColor(Zen.vermilion)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Rectangle().fill(Zen.paper.opacity(0.92)))
            .overlay(Rectangle().stroke(Zen.vermilion.opacity(0.6), lineWidth: 1))
            .offset(y: animate ? -58 : 0)
            .opacity(animate ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 0.9)) {
                    animate = true
                }
            }
    }
}

struct PressableFishStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .offset(y: configuration.isPressed ? 3 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}
