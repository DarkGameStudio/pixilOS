import SwiftUI
import PixelCore

struct AboutAppView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                PixelIcon(name: "about", size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text("像素禅 OS")
                        .font(.zen(22, weight: .bold))
                        .foregroundColor(Zen.ink)
                    Text("Pixel Zen OS · 版本 1.0「拈花」")
                        .font(.pixel(11, weight: .bold))
                        .foregroundColor(Zen.vermilion)
                    Text("一个以佛法为宗旨的像素操作系统")
                        .font(.pixel(10, weight: .medium))
                        .foregroundColor(Zen.ink.opacity(0.6))
                }
                Spacer(minLength: 0)
            }
            .padding(.bottom, 12)

            Rectangle()
                .fill(Zen.ink.opacity(0.2))
                .frame(height: 1)
                .padding(.bottom, 10)

            VStack(alignment: .leading, spacing: 6) {
                specRow("内核", "PXKernel · Objective-C 书写")
                specRow("界面", "SwiftUI + AppKit · Swift 书写")
                specRow("像素引擎", "PXCanvas 软件光栅渲染器")
                specRow("音声", "PXChime 实时合成木鱼与钟声")
                specRow("环境音", "AmbienceEngine · Swift 合成雨声与溪声")
                specRow("进程", "禅坐 经藏 公案 木鱼 日课 沙坛城")
                specRow("宗旨", "诸恶莫作，众善奉行，自净其意")
            }

            Spacer(minLength: 6)

            VStack(spacing: 4) {
                Text("一切有为法，如梦幻泡影，")
                    .font(.zen(13, weight: .medium))
                    .foregroundColor(Zen.ink.opacity(0.8))
                Text("如露亦如电，应作如是观。")
                    .font(.zen(13, weight: .medium))
                    .foregroundColor(Zen.ink.opacity(0.8))
                Text("愿一切众生，离苦得乐。")
                    .font(.zen(11, weight: .regular))
                    .foregroundColor(Zen.vermilion.opacity(0.85))
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Rectangle().fill(Zen.paperDim.opacity(0.6)))
            .overlay(Rectangle().stroke(Zen.ink.opacity(0.2), lineWidth: 1))
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Zen.paper)
    }

    private func specRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(key)
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(Zen.paper)
                .frame(width: 52)
                .padding(.vertical, 3)
                .background(Rectangle().fill(Zen.ink))
            Text(value)
                .font(.pixel(11, weight: .medium))
                .foregroundColor(Zen.ink.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
