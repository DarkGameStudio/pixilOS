import SwiftUI
import PixelCore

private struct PracticeItem: Identifiable {
    let id: String
    let title: String
    let note: String
}

struct KarmaAppView: View {
    @ObservedObject var bridge: KernelBridge

    private static let practices: [PracticeItem] = [
        PracticeItem(id: "zazen", title: "静坐", note: "观息一刻，心归当下"),
        PracticeItem(id: "sutra", title: "诵经", note: "般若为舟，照见五蕴"),
        PracticeItem(id: "charity", title: "行善", note: "随缘布施，利乐有情"),
        PracticeItem(id: "gratitude", title: "感恩", note: "知恩报恩，念众生恩")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("今日功课")
                    .font(.zen(18, weight: .bold))
                    .foregroundColor(Zen.ink)
                Spacer()
                Text("\(bridge.store.todayCompleted) / 4")
                    .font(.pixel(12, weight: .bold))
                    .foregroundColor(Zen.vermilion)
                    .monospacedDigit()
            }

            PixelProgressBar(value: Double(bridge.store.todayCompleted) / 4.0, fill: Zen.vermilion)
                .frame(height: 10)

            VStack(spacing: 0) {
                ForEach(Self.practices) { practice in
                    Button {
                        toggle(practice.id)
                    } label: {
                        HStack(spacing: 9) {
                            PixelCheckbox(checked: bridge.isChecked(practice.id))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(practice.title)
                                    .font(.zen(14, weight: .bold))
                                    .foregroundColor(Zen.ink)
                                Text(practice.note)
                                    .font(.pixel(9, weight: .medium))
                                    .foregroundColor(Zen.ink.opacity(0.55))
                            }
                            Spacer(minLength: 0)
                            Text("+10")
                                .font(.pixel(11, weight: .bold))
                                .foregroundColor(bridge.isChecked(practice.id) ? Zen.jade : Zen.ink.opacity(0.3))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Rectangle().fill(bridge.isChecked(practice.id) ? Zen.paper : Zen.paperDim.opacity(0.6)))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if practice.id != Self.practices.last?.id {
                        Rectangle().fill(Zen.ink.opacity(0.12)).frame(height: 1)
                    }
                }
            }
            .overlay(Rectangle().stroke(Zen.ink.opacity(0.35), lineWidth: 1))

            HStack(spacing: 8) {
                PixelStatTile(label: "功德", value: "\(bridge.merit)", accent: Zen.vermilion)
                PixelStatTile(label: "静坐", value: "\(bridge.store.zazenMinutes) 分", accent: Zen.jade)
                PixelStatTile(label: "诵经", value: "\(bridge.store.sutraCount) 遍", accent: Zen.gold)
            }

            HStack(spacing: 8) {
                PixelStatTile(label: "参案", value: "\(bridge.store.koanCount) 则", accent: Zen.lapis)
                PixelStatTile(label: "木鱼", value: "\(bridge.store.bellCount) 次", accent: Zen.lotus)
                PixelStatTile(label: "相续", value: "\(bridge.streakDays) 日", accent: Zen.ink)
            }

            Spacer(minLength: 0)

            Text("功德不在多少，只在当下一念觉照。")
                .font(.zen(11, weight: .regular))
                .foregroundColor(Zen.ink.opacity(0.55))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 2)
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Zen.paper)
    }

    private func toggle(_ id: String) {
        let newValue = !bridge.isChecked(id)
        bridge.setChecked(id, checked: newValue)
        if newValue {
            bridge.chime.playWoodenFish()
        }
    }
}
