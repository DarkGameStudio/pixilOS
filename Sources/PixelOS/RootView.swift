import SwiftUI
import PixelCore

struct RootView: View {
    @StateObject private var bridge: KernelBridge
    @StateObject private var zazen: ZazenEngine
    @StateObject private var ambience = AmbienceEngine()
    @State private var booted = false

    init() {
        let b = KernelBridge()
        _bridge = StateObject(wrappedValue: b)
        _zazen = StateObject(wrappedValue: ZazenEngine(bridge: b))
    }

    var body: some View {
        ZStack {
            if booted {
                DesktopView(bridge: bridge, zazen: zazen, ambience: ambience)
                    .transition(.opacity)
            } else {
                BootView(onFinished: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        booted = true
                    }
                })
                .transition(.opacity)
            }
            ScanlinesOverlay()
        }
        .frame(width: 1024, height: 680)
        .background(Zen.ink)
        .preferredColorScheme(.dark)
    }
}

/// Faint CRT scanlines over the whole screen.
struct ScanlinesOverlay: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            var y: CGFloat = 0
            while y < size.height {
                path.addRect(CGRect(x: 0, y: y, width: size.width, height: 1))
                y += 3
            }
            context.fill(path, with: .color(Color.black.opacity(0.08)))
        }
        .allowsHitTesting(false)
    }
}
