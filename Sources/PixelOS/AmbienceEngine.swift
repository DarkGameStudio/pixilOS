import Foundation
import Combine
import AVFoundation

enum AmbienceMode: Int, CaseIterable, Identifiable {
    case off
    case rain
    case stream

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .off: return "静"
        case .rain: return "雨声"
        case .stream: return "溪声"
        }
    }

    var note: String {
        switch self {
        case .off: return "万籁俱寂 · 反闻闻自性"
        case .rain: return "白噪声如夜雨 · 掩却尘嚣"
        case .stream: return "溪声便是广长舌"
        }
    }
}

/// Looping background ambience (BGM) synthesized in Swift and played through
/// AVAudioEngine: white noise (rain) and brown noise (mountain stream).
/// The 8-second buffers are generated so the loop wraps seamlessly.
final class AmbienceEngine: ObservableObject {
    @Published private(set) var mode: AmbienceMode = .off
    @Published private(set) var volume: Float = 0.35

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var buffers: [AmbienceMode: AVAudioPCMBuffer] = [:]
    private var engineReady = false

    private static let sampleRate: Double = 44_100
    private static let loopSeconds: Double = 8.0

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: Self.sampleRate, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    func toggle() {
        let all = AmbienceMode.allCases
        guard let index = all.firstIndex(of: mode) else {
            setMode(.rain)
            return
        }
        setMode(all[(index + 1) % all.count])
    }

    func setMode(_ newMode: AmbienceMode) {
        guard newMode != mode else { return }
        player.stop()
        mode = newMode
        guard newMode != .off else { return }
        guard ensureEngineRunning(), let buffer = buffer(for: newMode) else {
            mode = .off
            return
        }
        player.volume = volume
        player.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
        player.play()
    }

    func changeVolume(_ delta: Float) {
        let v = min(0.8, max(0.1, volume + delta))
        volume = v
        player.volume = v
    }

    private func ensureEngineRunning() -> Bool {
        if engineReady { return true }
        do {
            try engine.start()
            engineReady = true
            return true
        } catch {
            return false
        }
    }

    private func buffer(for mode: AmbienceMode) -> AVAudioPCMBuffer? {
        if let cached = buffers[mode] { return cached }
        guard let generated = Self.generateBuffer(mode: mode, format: format) else { return nil }
        buffers[mode] = generated
        return generated
    }

    // MARK: - Synthesis

    static func generateBuffer(mode: AmbienceMode, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        guard mode != .off else { return nil }
        let frameCount = AVAudioFrameCount(sampleRate * loopSeconds)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount
        guard let data = buffer.floatChannelData?[0] else { return nil }

        let n = Int(frameCount)
        var samples = [Float](repeating: 0, count: n)
        var rng = NoiseSource()

        switch mode {
        case .off:
            return nil
        case .rain:
            // White noise with a softened one-pole component and slow gusts.
            // The gust sines complete integer cycles per loop, and a single
            // random step at the wrap point is statistically identical to
            // white noise itself, so the loop stays seamless.
            var soft = 0.0
            for i in 0..<n {
                let t = Double(i) / sampleRate
                let w = rng.next()
                soft += 0.16 * (w - soft)
                let gust = 0.82
                    + 0.10 * sin(2.0 * .pi * 2.0 * t / loopSeconds)
                    + 0.08 * sin(2.0 * .pi * 3.0 * t / loopSeconds + 1.3)
                samples[i] = Float((0.75 * w + 0.25 * soft) * gust)
            }
        case .stream:
            // Brown noise (leaky integrator) with a linear detrend so the
            // first and last samples meet exactly at the loop point.
            var brown = 0.0
            for i in 0..<n {
                let w = rng.next()
                brown = brown * 0.986 + w * 0.055
                samples[i] = Float(brown)
            }
            let first = Double(samples[0])
            let last = Double(samples[n - 1])
            for i in 0..<n {
                let trend = first + (last - first) * Double(i) / Double(n - 1)
                samples[i] = Float(Double(samples[i]) - trend)
            }
        }

        var peak: Float = 0.0001
        for s in samples {
            let a = abs(s)
            if a > peak { peak = a }
        }
        let gain: Float = (mode == .rain) ? 0.5 : 0.62
        for i in 0..<n {
            data[i] = samples[i] / peak * gain
        }
        return buffer
    }
}

/// Deterministic uniform white-noise source in -1...1.
private struct NoiseSource {
    private var state: UInt64 = 0x9E37_79B9_7F4A_7C15

    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        let x = state >> 11
        return Double(x) / 4_503_599_627_370_496.0 - 1.0
    }
}
