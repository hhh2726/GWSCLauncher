import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var store: SessionStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section("服务器") {
                    kv("地址", "roscaelifer.thevakhovske.eu.org")
                    kv("在线", "\(store.info?.online ?? 0)")
                    kv("账户", "\(store.info?.accounts ?? 0)")
                }

                Section("启动参数") {
                    Text("-rosHost 89.39.121.137:80 -rlsslnocert -noSocialClub")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.primary)
                    Button("复制启动参数") {
                        UIPasteboard.general.string = "-rosHost 89.39.121.137:80 -rlsslnocert -noSocialClub"
                    }
                }

                Section {
                    Button("退出登录", role: .destructive) {
                        store.logout()
                        dismiss()
                    }
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func kv(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).foregroundColor(.secondary)
            Spacer()
            Text(v).foregroundColor(.primary)
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var store: SessionStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                if let p = store.profile {
                    Section("账号") {
                        kv("昵称", p.nickname)
                        kv("Rockstar ID", "\(p.rockstarId)")
                        kv("邮箱", p.email ?? "—")
                        kv("帮会标签", (p.crewTag?.isEmpty == false) ? p.crewTag! : "—")
                        kv("简介", (p.bio?.isEmpty == false) ? p.bio! : "—")
                    }
                }

                Section("社交") {
                    kv("好友", "\(store.friends?.friends.count ?? 0)")
                    kv("待处理请求", "\(store.friends?.incoming.count ?? 0)")
                    kv("在线玩家", "\(store.onlinePlayers.count)")
                }
            }
            .navigationTitle("Social Club")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
        .task { await store.refreshAll() }
    }

    private func kv(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top) {
            Text(k).foregroundColor(.secondary)
            Spacer(minLength: 12)
            Text(v).multilineTextAlignment(.trailing)
        }
    }
}

struct TicketView: View {
    @EnvironmentObject var store: SessionStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("一次性启动票据")
                        .font(.system(size: 20, weight: .heavy))

                    Text(store.ticket ?? "—")
                        .font(.system(size: 12, design: .monospaced))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.black.opacity(0.35))
                        .cornerRadius(6)
                        .textSelection(.enabled)

                    Button("复制票据") {
                        UIPasteboard.general.string = store.ticket ?? ""
                    }

                    Divider()

                    Text("启动参数")
                        .font(.system(size: 16, weight: .bold))
                    Text("-rosHost 89.39.121.137:80 -rlsslnocert -noSocialClub")
                        .font(.system(size: 12, design: .monospaced))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.black.opacity(0.35))
                        .cornerRadius(6)

                    Text("说明")
                        .font(.system(size: 16, weight: .bold))
                    Text("本启动器已用你的 GWSC 账号登录，并成功向服务器申请了一次性启动票据。真正进入战局还需要安装 GWSC 适配的游戏本体：现有 Blackport 版 GTA5 不含 GWSC 联机实现，无法凭该票据进入服务器。")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.muted)
                }
                .padding(20)
            }
            .navigationTitle("启动")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        store.showTicket = false
                        dismiss()
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
