import Foundation
import SwiftUI
import PixelCore

struct SutraText: Identifiable {
    let id: String
    let title: String
    let source: String
    let paragraphs: [String]
}

enum SutraLibrary {
    static let texts: [SutraText] = [
        SutraText(
            id: "heart",
            title: "般若心经",
            source: "唐三藏法师玄奘 译",
            paragraphs: [
                "观自在菩萨，行深般若波罗蜜多时，照见五蕴皆空，度一切苦厄。",
                "舍利子，色不异空，空不异色，色即是空，空即是色，受想行识，亦复如是。舍利子，是诸法空相，不生不灭，不垢不净，不增不减。",
                "是故空中无色，无受想行识，无眼耳鼻舌身意，无色声香味触法，无眼界，乃至无意识界。无无明，亦无无明尽，乃至无老死，亦无老死尽。无苦集灭道，无智亦无得。",
                "以无所得故，菩提萨埵，依般若波罗蜜多故，心无挂碍，无挂碍故，无有恐怖，远离颠倒梦想，究竟涅槃。三世诸佛，依般若波罗蜜多故，得阿耨多罗三藐三菩提。",
                "故知般若波罗蜜多，是大神咒，是大明咒，是无上咒，是无等等咒，能除一切苦，真实不虚。",
                "故说般若波罗蜜多咒，即说咒曰：揭谛揭谛，波罗揭谛，波罗僧揭谛，菩提萨婆诃。"
            ]
        ),
        SutraText(
            id: "impermanence",
            title: "无常偈",
            source: "《大般涅槃经》",
            paragraphs: [
                "诸行无常，是生灭法。",
                "生灭灭已，寂灭为乐。"
            ]
        ),
        SutraText(
            id: "arising",
            title: "缘起偈",
            source: "《浴佛功德经》",
            paragraphs: [
                "诸法从缘起，如来说是因。",
                "彼法因缘尽，是大沙门说。"
            ]
        ),
        SutraText(
            id: "diamond",
            title: "金刚四句",
            source: "《金刚般若波罗蜜经》",
            paragraphs: [
                "一切有为法，如梦幻泡影，",
                "如露亦如电，应作如是观。"
            ]
        ),
        SutraText(
            id: "platform",
            title: "菩提偈",
            source: "六祖惠能",
            paragraphs: [
                "菩提本无树，明镜亦非台。",
                "本来无一物，何处惹尘埃。"
            ]
        ),
        SutraText(
            id: "precepts",
            title: "七佛通戒",
            source: "《增一阿含经》",
            paragraphs: [
                "诸恶莫作，众善奉行，",
                "自净其意，是诸佛教。"
            ]
        ),
        SutraText(
            id: "eight",
            title: "八大人觉",
            source: "《佛说八大人觉经》",
            paragraphs: [
                "第一觉悟：世间无常，国土危脆；四大苦空，五阴无我；生灭变异，虚伪无主；心是恶源，形为罪薮；如是观察，渐离生死。"
            ]
        ),
        SutraText(
            id: "vows",
            title: "四弘誓愿",
            source: "《禅门日诵》",
            paragraphs: [
                "众生无边誓愿度，烦恼无尽誓愿断，",
                "法门无量誓愿学，佛道无上誓愿成。"
            ]
        ),
        SutraText(
            id: "dedication",
            title: "回向偈",
            source: "《禅门日诵》",
            paragraphs: [
                "愿以此功德，庄严佛净土。上报四重恩，下济三途苦。",
                "若有见闻者，悉发菩提心。尽此一报身，同生极乐国。"
            ]
        ),
        SutraText(
            id: "arising-law",
            title: "缘起法",
            source: "《杂阿含经》",
            paragraphs: [
                "此有故彼有，此生故彼生；",
                "此无故彼无，此灭故彼灭。"
            ]
        ),
        SutraText(
            id: "avatamsaka",
            title: "华严偈",
            source: "《华严经·觉林菩萨偈》",
            paragraphs: [
                "若人欲了知，三世一切佛，",
                "应观法界性，一切唯心造。"
            ]
        ),
        SutraText(
            id: "ear-root",
            title: "耳根圆通",
            source: "《大佛顶首楞严经·观世音菩萨耳根圆通章》",
            paragraphs: [
                "初于闻中，入流亡所。所入既寂，动静二相，了然不生。",
                "如是渐增，闻所闻尽；尽闻不住，觉所觉空；",
                "空觉极圆，空所空灭；生灭既灭，寂灭现前。"
            ]
        ),
        SutraText(
            id: "refuge",
            title: "三皈依",
            source: "《禅门日诵》",
            paragraphs: [
                "自皈依佛，当愿众生，体解大道，发无上心。",
                "自皈依法，当愿众生，深入经藏，智慧如海。",
                "自皈依僧，当愿众生，统理大众，一切无碍。"
            ]
        )
    ]
}

struct SutraAppView: View {
    @ObservedObject var bridge: KernelBridge
    @State private var selectedId: String = SutraLibrary.texts[0].id
    @State private var toastVisible = false

    private var selected: SutraText {
        SutraLibrary.texts.first(where: { $0.id == selectedId }) ?? SutraLibrary.texts[0]
    }

    var body: some View {
        HStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    Text("经藏 · \(SutraLibrary.texts.count) 部")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(Zen.vermilion)
                        .padding(.bottom, 4)
                    ForEach(SutraLibrary.texts) { text in
                        Button {
                            selectedId = text.id
                        } label: {
                            HStack(spacing: 4) {
                                Rectangle()
                                    .fill(text.id == selectedId ? Zen.gold : Color.clear)
                                    .frame(width: 3, height: 12)
                                Text(text.title)
                                    .font(.zen(13, weight: text.id == selectedId ? .bold : .regular))
                                    .foregroundColor(Zen.ink)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 4)
                            .padding(.horizontal, 4)
                            .background(Rectangle().fill(text.id == selectedId ? Zen.paper.opacity(0.75) : Color.clear))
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
            .frame(width: 128)
            .background(Zen.paperDim)

            Rectangle().fill(Zen.ink.opacity(0.25)).frame(width: 1)

            VStack(alignment: .leading, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(selected.title)
                            .font(.zen(20, weight: .bold))
                            .foregroundColor(Zen.ink)
                        Text(selected.source)
                            .font(.pixel(10, weight: .medium))
                            .foregroundColor(Zen.ink.opacity(0.55))
                        Rectangle()
                            .fill(Zen.ink.opacity(0.2))
                            .frame(height: 1)
                            .padding(.vertical, 2)
                        ForEach(selected.paragraphs.indices, id: \.self) { idx in
                            Text(selected.paragraphs[idx])
                                .font(.zen(15, weight: .regular))
                                .foregroundColor(Zen.ink.opacity(0.92))
                                .lineSpacing(9)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 16)
                    .padding(.bottom, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Rectangle().fill(Zen.ink.opacity(0.18)).frame(height: 1)

                HStack(spacing: 10) {
                    Button {
                        bridge.recordSutra()
                        bridge.chime.playWoodenFish()
                        toastVisible = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                            toastVisible = false
                        }
                    } label: {
                        Text("诵毕 · 功德 +3")
                    }
                    .buttonStyle(.pixelVermilion)

                    if toastVisible {
                        Text("已记入功德")
                            .font(.pixel(10, weight: .bold))
                            .foregroundColor(Zen.jade)
                    }

                    Spacer(minLength: 0)

                    Text("已诵 \(bridge.store.sutraCount) 遍")
                        .font(.pixel(11, weight: .medium))
                        .foregroundColor(Zen.ink.opacity(0.65))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Zen.paperDim.opacity(0.55))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Zen.paper)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Zen.paper)
    }
}
