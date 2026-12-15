import SwiftUI
import PixelCore

struct PixelButtonStyle: ButtonStyle {
    var fill: Color = Zen.ink
    var text: Color = Zen.paper
    var border: Color = Zen.ink
    var horizontal: CGFloat = 10
    var vertical: CGFloat = 5
    var font: Font = .pixel(12, weight: .bold)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(font)
            .foregroundColor(text)
            .padding(.horizontal, horizontal)
            .padding(.vertical, vertical)
            .background(Rectangle().fill(fill))
            .overlay(Rectangle().stroke(border, lineWidth: 2))
            .background(Rectangle().fill(Color.black.opacity(0.22)).offset(x: 2, y: 2))
            .opacity(configuration.isPressed ? 0.82 : 1.0)
            .offset(x: configuration.isPressed ? 1 : 0, y: configuration.isPressed ? 1 : 0)
    }
}

extension ButtonStyle where Self == PixelButtonStyle {
    static var pixelInk: PixelButtonStyle {
        PixelButtonStyle(fill: Zen.ink, text: Zen.paper, border: Zen.ink)
    }

    static var pixelGold: PixelButtonStyle {
        PixelButtonStyle(fill: Zen.gold, text: Zen.ink, border: Zen.ink)
    }

    static var pixelVermilion: PixelButtonStyle {
        PixelButtonStyle(fill: Zen.vermilion, text: Zen.paper, border: Zen.ink)
    }

    static var pixelPaper: PixelButtonStyle {
        PixelButtonStyle(fill: Zen.paperDim, text: Zen.ink, border: Zen.ink)
    }
}

struct PixelCard<Content: View>: View {
    var fill: Color = Zen.paperDim
    var border: Color = Zen.ink
    let content: Content

    init(fill: Color = Zen.paperDim,
         border: Color = Zen.ink,
         @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.border = border
        self.content = content()
    }

    var body: some View {
        content
            .padding(10)
            .background(Rectangle().fill(fill))
            .overlay(Rectangle().stroke(border, lineWidth: 2))
    }
}

struct PixelCheckbox: View {
    let checked: Bool

    var body: some View {
        ZStack {
            Rectangle().fill(checked ? Zen.vermilion : Zen.paper)
            Rectangle().stroke(Zen.ink, lineWidth: 2)
            if checked {
                Text("✓")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(Zen.paper)
            }
        }
        .frame(width: 18, height: 18)
    }
}

struct PixelProgressBar: View {
    let value: Double
    var fill: Color = Zen.gold
    var track: Color = Zen.paperShade

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(track)
                Rectangle().fill(fill)
                    .frame(width: max(0.0, min(1.0, value)) * geo.size.width)
            }
            .overlay(Rectangle().stroke(Zen.ink, lineWidth: 2))
        }
        .frame(height: 12)
    }
}

struct PixelStatTile: View {
    let label: String
    let value: String
    var accent: Color = Zen.vermilion

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.pixel(10, weight: .semibold))
                .foregroundColor(Zen.ink.opacity(0.6))
            Text(value)
                .font(.pixel(19, weight: .heavy))
                .foregroundColor(Zen.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Rectangle().fill(Zen.paper))
        .overlay(alignment: .leading) {
            Rectangle().fill(accent).frame(width: 3)
        }
        .overlay(Rectangle().stroke(Zen.ink.opacity(0.25), lineWidth: 1))
    }
}

struct PixelIcon: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Image(nsImage: PXArt.icon(name))
            .interpolation(.none)
            .resizable()
            .frame(width: size, height: size)
    }
}
