import SwiftUI
import PixelCore

struct PixelWindowView: View {
    @ObservedObject var bridge: KernelBridge
    @ObservedObject var zazen: ZazenEngine
    @ObservedObject var ambience: AmbienceEngine
    let window: PXWindow

    @State private var dragOrigin: CGPoint? = nil

    private var isFocused: Bool {
        bridge.windows.last?.identifier == window.identifier
    }

    var body: some View {
        VStack(spacing: 0) {
            titleBar
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Zen.paper)
        }
        .background(
            Rectangle()
                .fill(Color.black.opacity(0.38))
                .offset(x: 5, y: 5)
        )
        .overlay(Rectangle().stroke(Zen.ink, lineWidth: 2))
        .simultaneousGesture(
            TapGesture().onEnded {
                if !isFocused {
                    bridge.focus(window.identifier)
                }
            }
        )
    }

    private var titleBar: some View {
        HStack(spacing: 6) {
            PixelIcon(name: window.appIdentifier, size: 16)
            Text(window.title)
                .font(.pixel(12, weight: .bold))
                .foregroundColor(isFocused ? Zen.paper : Zen.paper.opacity(0.65))
            Spacer(minLength: 4)
            Button {
                bridge.close(window.identifier)
            } label: {
                ZStack {
                    Rectangle().fill(Zen.vermilion)
                    Rectangle().stroke(Zen.paper.opacity(0.7), lineWidth: 1)
                    Text("×")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(Zen.paper)
                        .offset(y: -1)
                }
                .frame(width: 18, height: 18)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 7)
        .frame(height: 26)
        .frame(maxWidth: .infinity)
        .background(isFocused ? Zen.ink : Zen.inkSoft)
        .overlay(alignment: .bottom) {
            Rectangle().fill(isFocused ? Zen.gold : Color.clear).frame(height: 2)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .named("desktop"))
                .onChanged { value in
                    if dragOrigin == nil {
                        dragOrigin = CGPoint(x: CGFloat(window.x), y: CGFloat(window.y))
                        if !isFocused {
                            bridge.focus(window.identifier)
                        }
                    }
                    guard let origin = dragOrigin else { return }
                    bridge.move(
                        window.identifier,
                        toX: Double(origin.x + value.translation.width),
                        y: Double(origin.y + value.translation.height)
                    )
                }
                .onEnded { _ in
                    dragOrigin = nil
                }
        )
    }

    @ViewBuilder
    private var content: some View {
        switch window.appIdentifier {
        case "zazen":
            ZazenAppView(engine: zazen, bridge: bridge, ambience: ambience)
        case "sutra":
            SutraAppView(bridge: bridge)
        case "koan":
            KoanAppView(bridge: bridge)
        case "fish":
            WoodenFishAppView(bridge: bridge)
        case "karma":
            KarmaAppView(bridge: bridge)
        case "sand":
            SandAppView()
        case "about":
            AboutAppView()
        default:
            Text("无所住")
                .font(.pixel(12, weight: .bold))
                .foregroundColor(Zen.ink)
                .padding()
        }
    }
}
