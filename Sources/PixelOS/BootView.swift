import Foundation
import SwiftUI
import PixelCore

struct BootView: View {
    var onFinished: () -> Void

    @State private var visibleLines = 0
    @State private var extraTicks = 0
    @State private var progress: CGFloat = 0
    @State private var finished = false
    @State private var blink = false
    @State private var timer: Timer? = nil

    let lines: [String] = PXKernel.shared().bootLog()

    private var visibleCount: Int {
        min(visibleLines, lines.count)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Zen.night

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    PixelIcon(name: "zazen", size: 24)
                    Text("像素禅 OS")
                        .font(.pixel(16, weight: .heavy))
                        .foregroundColor(Zen.gold)
                    Text("PIXEL ZEN OS")
                        .font(.pixel(11, weight: .semibold))
                        .foregroundColor(Zen.paper.opacity(0.45))
                }
                Text("一花一世界 · 一像素一净土")
                    .font(.zen(12, weight: .regular))
                    .foregroundColor(Zen.paper.opacity(0.5))
                    .padding(.top, 6)

                Spacer().frame(height: 46)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(0..<visibleCount, id: \.self) { idx in
                        Text(lines[idx])
                            .font(.pixel(12, weight: .medium))
                            .foregroundColor(lines[idx].hasPrefix("[PXKernel] 启动完成") ? Zen.gold : Zen.paper.opacity(0.88))
                    }
                    if visibleLines >= lines.count {
                        Rectangle()
                            .fill(Zen.gold)
                            .frame(width: 9, height: 14)
                            .opacity(blink ? 1.0 : 0.15)
                            .animation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true), value: blink)
                            .onAppear {
                                blink = true
                            }
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    PixelProgressBar(value: Double(progress), fill: Zen.gold, track: Color(hex: 0x2A2F3A))
                        .frame(width: 360)
                    Text("\(Int(progress * 100))%")
                        .font(.pixel(11, weight: .bold))
                        .foregroundColor(Zen.gold)
                        .monospacedDigit()
                }
                Spacer().frame(height: 14)
                Text("点击任意处跳过")
                    .font(.pixel(10, weight: .medium))
                    .foregroundColor(Zen.paper.opacity(0.35))
            }
            .padding(.leading, 94)
            .padding(.top, 62)
            .padding(.bottom, 36)
        }
        .frame(width: 1024, height: 680)
        .contentShape(Rectangle())
        .onTapGesture {
            finish()
        }
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }

    private func startTimer() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: 0.22, repeats: true) { _ in
            guard !finished else { return }
            if visibleLines < lines.count {
                visibleLines += 1
                progress = CGFloat(visibleLines) / CGFloat(lines.count)
            } else if extraTicks < 4 {
                extraTicks += 1
            } else {
                finish()
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        timer?.invalidate()
        timer = nil
        onFinished()
    }
}
