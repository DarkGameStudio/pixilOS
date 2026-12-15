import SwiftUI
import PixelCore

struct ZazenAppView: View {
    @ObservedObject var engine: ZazenEngine
    @ObservedObject var bridge: KernelBridge
    @ObservedObject var ambience: AmbienceEngine

    private static let durations = [1, 5, 10, 20]

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                HStack(spacing: 5) {
                    ForEach(Self.durations, id: \.self) { minutes in
                        Button("\(minutes) 分") {
                            engine.select(minutes: minutes)
                        }
                        .buttonStyle(PixelButtonStyle(
                            fill: engine.selectedMinutes == minutes ? Zen.ink : Zen.paperDim,
                            text: engine.selectedMinutes == minutes ? Zen.paper : Zen.ink,
                            border: Zen.ink,
                            horizontal: 9,
                            vertical: 4,
                            font: .pixel(11, weight: .bold)
                        ))
                        .disabled(engine.isRunning)
                        .opacity(engine.isRunning && engine.selectedMinutes != minutes ? 0.45 : 1.0)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)

                BreathRingView(engine: engine)
                    .frame(height: 170)
                    .padding(.top, 2)

                Text(ZazenEngine.clock(engine.remainingSeconds))
                    .font(.pixel(38, weight: .heavy))
                    .foregroundColor(Zen.ink)
                    .monospacedDigit()

                Text(caption)
                    .font(.pixel(11, weight: .medium))
                    .foregroundColor(Zen.ink.opacity(0.6))
                    .padding(.top, 3)

                HStack(spacing: 10) {
                    Button(primaryTitle) {
                        engine.toggle()
                    }
                    .buttonStyle(PixelButtonStyle(
                        fill: engine.isRunning ? Zen.jade : Zen.vermilion,
                        text: Zen.paper,
                        border: Zen.ink,
                        horizontal: 18,
                        vertical: 7,
                        font: .pixel(13, weight: .heavy)
                    ))

                    Button("重置") {
                        engine.reset()
                    }
                    .buttonStyle(PixelButtonStyle(
                        fill: Zen.paperDim,
                        text: Zen.ink,
                        border: Zen.ink,
                        horizontal: 14,
                        vertical: 7,
                        font: .pixel(12, weight: .bold)
                    ))
                }
                .padding(.top, 14)

                ambienceRow
                    .padding(.top, 8)

                Spacer(minLength: 6)

                Text("已坐 \(engine.completedSessions) 坐 · 累计 \(bridge.store.zazenMinutes) 分钟 · 每坐每分钟功德 +2")
                    .font(.pixel(10, weight: .medium))
                    .foregroundColor(Zen.ink.opacity(0.55))
                    .padding(.bottom, 10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let message = engine.completionMessage {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        PixelIcon(name: "zazen", size: 20)
                        Text(message)
                            .font(.pixel(12, weight: .bold))
                            .foregroundColor(Zen.paper)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Rectangle().fill(Zen.ink))
                    .overlay(Rectangle().stroke(Zen.gold, lineWidth: 2))
                    .padding(.bottom, 46)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Zen.paper)
    }

    private var primaryTitle: String {
        if engine.isRunning { return "暂停" }
        return engine.hasPaused ? "继续" : "开始"
    }

    private var caption: String {
        if engine.isRunning { return "观息 · 吸气四秒 · 屏息两秒 · 呼气六秒" }
        return engine.hasPaused ? "歇即菩提 · 准备好了再继续" : "万缘放下 · 只管打坐"
    }

    /// Ambience picker: off / white-noise rain / brown-noise stream, with volume.
    private var ambienceRow: some View {
        VStack(spacing: 3) {
            HStack(spacing: 5) {
                Text("环境音")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(Zen.ink.opacity(0.7))
                ForEach(AmbienceMode.allCases) { mode in
                    Button(mode.label) {
                        ambience.setMode(mode)
                    }
                    .buttonStyle(PixelButtonStyle(
                        fill: ambience.mode == mode ? (mode == .off ? Zen.ink : Zen.jade) : Zen.paperDim,
                        text: ambience.mode == mode ? Zen.paper : Zen.ink,
                        border: Zen.ink,
                        horizontal: 7,
                        vertical: 2,
                        font: .pixel(10, weight: .bold)
                    ))
                }
                Spacer(minLength: 0)
                Button("−") {
                    ambience.changeVolume(-0.05)
                }
                .buttonStyle(PixelButtonStyle(
                    fill: Zen.paperDim,
                    text: Zen.ink,
                    border: Zen.ink,
                    horizontal: 7,
                    vertical: 2,
                    font: .pixel(10, weight: .heavy)
                ))
                Text("\(Int(ambience.volume * 100))")
                    .font(.pixel(10, weight: .bold))
                    .foregroundColor(Zen.ink.opacity(0.7))
                    .monospacedDigit()
                    .frame(width: 30)
                Button("＋") {
                    ambience.changeVolume(0.05)
                }
                .buttonStyle(PixelButtonStyle(
                    fill: Zen.paperDim,
                    text: Zen.ink,
                    border: Zen.ink,
                    horizontal: 7,
                    vertical: 2,
                    font: .pixel(10, weight: .heavy)
                ))
            }
            Text(ambience.mode.note)
                .font(.pixel(9, weight: .medium))
                .foregroundColor(Zen.ink.opacity(0.5))
        }
        .padding(.horizontal, 14)
    }
}

struct BreathRingView: View {
    @ObservedObject var engine: ZazenEngine

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.08)) { context in
            let breath = engine.breath(at: context.date)
            let diameter = 112.0 * breath.scale
            VStack(spacing: 2) {
                ZStack {
                    Circle()
                        .stroke(Zen.ink.opacity(0.16), lineWidth: 2)
                        .frame(width: 126, height: 126)
                    Circle()
                        .fill(Zen.gold.opacity(0.20))
                        .frame(width: diameter, height: diameter)
                    Circle()
                        .stroke(engine.isRunning ? Zen.jade : Zen.ink.opacity(0.32), lineWidth: 3)
                        .frame(width: diameter, height: diameter)
                    PixelIcon(name: "zazen", size: 62)
                }
                .frame(width: 156, height: 140)
                Text(breath.label)
                    .font(.pixel(12, weight: .bold))
                    .foregroundColor(Zen.ink.opacity(0.8))
                    .frame(height: 18)
            }
        }
    }
}
