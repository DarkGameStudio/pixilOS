import Foundation
import SwiftUI
import PixelCore

struct Koan: Identifiable {
    let id: String
    let title: String
    let caseText: String
    let insight: String
}

enum KoanLibrary {
    static let koans: [Koan] = [
        Koan(
            id: "wuzi",
            title: "赵州狗子",
            caseText: "僧问赵州：“狗子还有佛性也无？”州云：“无。”",
            insight: "无门慧开评曰：参个“无”字，昼夜提撕。莫作虚无会，莫作有无会。这一个“无”字，不是没有，而是放下是非计较的那一念。且道：狗子佛性，在何处安身？"
        ),
        Koan(
            id: "cypress",
            title: "庭前柏树子",
            caseText: "僧问赵州：“如何是祖师西来意？”州云：“庭前柏树子。”",
            insight: "祖师西来意，不在西天，不在经卷，就在眼下庭前的柏树子里。若向远处寻，愈寻愈远；一回眼，柏树子正在庭前。"
        ),
        Koan(
            id: "tea",
            title: "吃茶去",
            caseText: "赵州问新到僧：“曾到此间么？”僧云：“曾到。”州云：“吃茶去。”又问一僧，僧云：“不曾到。”州云：“吃茶去。”",
            insight: "来过也好，没来过也好，一碗茶现成。禅不在别处，就在这一盏茶、这一刻。放下分别，吃茶去。"
        ),
        Koan(
            id: "onehand",
            title: "只手之声",
            caseText: "两掌相击，有声；只手之声，如何？",
            insight: "白隐禅师以此问逼拶学人：放下概念，放下比量。听见那无声之声时，你便听见了自己。"
        ),
        Koan(
            id: "face",
            title: "本来面目",
            caseText: "惠能谓惠明曰：“不思善，不思恶，正与么时，那个是明上座本来面目？”",
            insight: "善恶不思，是非不立，那个不曾生、不曾灭的，是谁？莫向外问，回光便是。"
        ),
        Koan(
            id: "bamboo",
            title: "一击忘所知",
            caseText: "香严智闲禅师除草，瓦砾击竹作声，廓然大悟，乃云：“一击忘所知，更不假修持。”",
            insight: "竹声一响，不是竹声说了什么，而是他多年所参，一时脱落。因缘时节，急不得，也躲不过。"
        )
    ]
}

struct KoanAppView: View {
    @ObservedObject var bridge: KernelBridge
    @State private var selectedId: String = KoanLibrary.koans[0].id
    @State private var revealed: Set<String> = []

    private var selected: Koan {
        KoanLibrary.koans.first(where: { $0.id == selectedId }) ?? KoanLibrary.koans[0]
    }

    private var isRevealed: Bool {
        revealed.contains(selected.id) || bridge.isKoanSeen(selected.id)
    }

    var body: some View {
        HStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    Text("公案")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(Zen.vermilion)
                        .padding(.bottom, 4)
                    ForEach(KoanLibrary.koans) { koan in
                        Button {
                            selectedId = koan.id
                        } label: {
                            HStack(spacing: 4) {
                                Rectangle()
                                    .fill(koan.id == selectedId ? Zen.gold : Color.clear)
                                    .frame(width: 3, height: 12)
                                Text(koan.title)
                                    .font(.zen(13, weight: koan.id == selectedId ? .bold : .regular))
                                    .foregroundColor(Zen.ink)
                                Spacer(minLength: 0)
                                if bridge.isKoanSeen(koan.id) {
                                    Text("参")
                                        .font(.pixel(9, weight: .bold))
                                        .foregroundColor(Zen.vermilion)
                                }
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 4)
                            .background(Rectangle().fill(koan.id == selectedId ? Zen.paper.opacity(0.75) : Color.clear))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 12)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: 122)
            .background(Zen.paperDim)

            Rectangle().fill(Zen.ink.opacity(0.25)).frame(width: 1)

            VStack(alignment: .leading, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(selected.title)
                            .font(.zen(20, weight: .bold))
                            .foregroundColor(Zen.ink)

                        Text("举")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(Zen.paper)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Rectangle().fill(Zen.ink))

                        Text(selected.caseText)
                            .font(.zen(15, weight: .regular))
                            .foregroundColor(Zen.ink)
                            .lineSpacing(8)
                            .fixedSize(horizontal: false, vertical: true)

                        if isRevealed {
                            Rectangle()
                                .fill(Zen.ink.opacity(0.18))
                                .frame(height: 1)
                                .padding(.vertical, 2)
                            Text("体会")
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(Zen.paper)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Rectangle().fill(Zen.vermilion))
                            Text(selected.insight)
                                .font(.zen(14, weight: .regular))
                                .foregroundColor(Zen.ink.opacity(0.86))
                                .lineSpacing(8)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            Button {
                                reveal()
                            } label: {
                                HStack(spacing: 6) {
                                    PixelIcon(name: "koan", size: 18)
                                    Text("参一参 · 功德 +5")
                                }
                            }
                            .buttonStyle(.pixelVermilion)
                            .padding(.top, 6)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Rectangle().fill(Zen.ink.opacity(0.18)).frame(height: 1)

                HStack {
                    Text("不立文字，直指人心；见性成佛。")
                        .font(.zen(11, weight: .regular))
                        .foregroundColor(Zen.ink.opacity(0.55))
                    Spacer(minLength: 0)
                    Text("已参 \(bridge.store.koanCount) 则")
                        .font(.pixel(11, weight: .medium))
                        .foregroundColor(Zen.ink.opacity(0.65))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Zen.paperDim.opacity(0.55))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Zen.paper)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Zen.paper)
    }

    private func reveal() {
        withAnimation(.easeInOut(duration: 0.25)) {
            revealed.insert(selected.id)
        }
        bridge.recordKoan(selected.id)
        bridge.chime.playWoodenFish()
    }
}
