import SwiftUI
import PixelCore

struct SandAppView: View {
    private struct Phase {
        let erosion: Double
        let title: String
        let note: String
    }

    private static func phase(at t: Double) -> Phase {
        if t < 9 {
            return Phase(erosion: 0, title: "住", note: "一沙一世界 · 坛城圆满")
        } else if t < 27 {
            return Phase(erosion: (t - 9) / 18, title: "坏", note: "诸行无常 · 一沙一沙散去")
        } else {
            return Phase(erosion: 1, title: "空", note: "本来无一物 · 扫去还空")
        }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { context in
            let t = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 32.0)
            let phase = Self.phase(at: t)

            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Text("沙坛城")
                        .font(.zen(17, weight: .bold))
                        .foregroundColor(Zen.paper)
                    Spacer()
                    Text(phase.title)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(Zen.gold)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                ZStack {
                    Rectangle().fill(Color(hex: 0x141B2C))
                    Rectangle().stroke(Zen.gold.opacity(0.35), lineWidth: 1)
                    Image(nsImage: PXArt.sandMandala(erosion: phase.erosion))
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 244, height: 244)
                }
                .frame(width: 256, height: 256)
                .padding(.top, 10)

                Text(phase.note)
                    .font(.pixel(11, weight: .bold))
                    .foregroundColor(Zen.goldLight)
                    .padding(.top, 10)

                Text("成住坏空，周而复始；沙坛城终将扫去，\n正如一切有为法，应作如是观。")
                    .font(.zen(11, weight: .regular))
                    .foregroundColor(Zen.paper.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 8)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Zen.ink)
        }
    }
}
