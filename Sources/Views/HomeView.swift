import SwiftUI

enum TopTab: String, CaseIterable {
    case online = "在线"
    case story = "故事"
    case mods = "模组"
}

enum PanelTab: String, CaseIterable {
    case friends = "好友"
    case online = "在线玩家"
    case news = "新闻"
}

struct HomeView: View {
    @EnvironmentObject var store: SessionStore
    @State private var tab: TopTab = .online
    @State private var panelTab: PanelTab = .friends
    @State private var panelVisible = true
    @State private var showSettings = false
    @State private var showProfile = false
    @State private var showTicketSheet = false
    @State private var toast: String?
    @State private var toastTask: Task<Void, Never>?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background

                VStack(spacing: 0) {
                    topBar
                    if tab == .online {
                        onlineBody(geo)
                    } else {
                        placeholderBody
                    }
                    Spacer(minLength: 0)
                    bottomBar
                }

                if let t = toast {
                    VStack {
                        Spacer()
                        Text(t)
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.black.opacity(0.82))
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
                            .clipShape(Capsule())
                            .padding(.bottom, 58)
                    }
                    .transition(.opacity)
                }
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView().environmentObject(store) }
        .sheet(isPresented: $showProfile) { ProfileView().environmentObject(store) }
        .sheet(isPresented: $store.showTicket) { TicketView().environmentObject(store) }
        .task { await store.refreshAll() }
    }

    // MARK: - Background
    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x140B22), Color(hex: 0x2A1430), Color(hex: 0x0C0714)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Theme.accent.opacity(0.16))
                .frame(width: 420, height: 420)
                .blur(radius: 120)
                .offset(x: 260, y: -60)
            Circle()
                .fill(Color(hex: 0x5B9BD5).opacity(0.14))
                .frame(width: 380, height: 380)
                .blur(radius: 120)
                .offset(x: -280, y: 80)
        }
        .ignoresSafeArea()
    }

    // MARK: - Top bar
    private var topBar: some View {
        HStack(spacing: 10) {
            keyCap("L1")
            ForEach(TopTab.allCases, id: \.self) { t in
                Button { tab = t } label: {
                    Text(t.rawValue)
                        .font(.system(size: 16, weight: .bold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(tab == t ? Color.white : Color.white.opacity(0.06))
                        .foregroundColor(tab == t ? .black : .white.opacity(0.85))
                        .cornerRadius(3)
                }
                .buttonStyle(.plain)
            }
            keyCap("R1")

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(store.profile?.nickname ?? "")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                Text("★ \(store.profile?.rockstarId ?? 0)")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.muted)
            }

            Button { store.logout() } label: {
                ZStack {
                    Circle().fill(Theme.accent).frame(width: 38, height: 38)
                    Text("X")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundColor(Color(hex: 0x241603))
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
    }

    private func keyCap(_ s: String) -> some View {
        Text(s)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.08))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.25), lineWidth: 1))
            .cornerRadius(4)
    }

    // MARK: - Online body
    private func onlineBody(_ geo: GeometryProxy) -> some View {
        let panelH = max(200, geo.size.height - 130)
        let panelW = min(440, max(300, geo.size.width * 0.48))
        return HStack(alignment: .top, spacing: 16) {
            heroView
            Spacer(minLength: 0)
            if panelVisible {
                panelView(height: panelH)
                    .frame(width: panelW)
            } else {
                Button {
                    panelVisible = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "person.2.fill")
                        Text("好友")
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(20)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
    }

    // MARK: - Hero
    private var heroView: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(
                        colors: [Color(hex: 0x3A1C5A), Color(hex: 0x7A2D1E), Color(hex: 0x1B0F2A)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 220, height: 118)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("ONLINE")
                        .font(.system(size: 30, weight: .black))
                        .foregroundColor(.white)
                    Text("GOONERAL WHEELCHAIR SOCIAL CLUB")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(Theme.accent)
                }
                .padding(10)
            }

            Text("在线游戏")
                .font(.system(size: 20, weight: .heavy))
                .foregroundColor(Theme.blue)

            Text("\(store.profile?.nickname ?? "") • \(store.info?.name ?? "Gooneral Wheelchair Social Club")")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.82))

            if let p = store.profile, let bio = p.bio, !bio.isEmpty {
                Text(bio)
                    .font(.system(size: 11))
                    .foregroundColor(Theme.muted)
                    .lineLimit(2)
            }
        }
    }

    // MARK: - Right panel
    @ViewBuilder
    private func panelView(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("好友")
                    .font(.system(size: 19, weight: .heavy))
                    .foregroundColor(.white)
                Text("\(friendsOnlineCount)/\(friendsTotalCount)")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                Spacer()
                Button { panelVisible = false } label: {
                    Text("×")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.muted)
                }
                .buttonStyle(.plain)
            }

            Picker("", selection: $panelTab) {
                ForEach(PanelTab.allCases, id: \.self) { t in
                    Text(t.rawValue).tag(t)
                }
            }
            .pickerStyle(.segmented)

            switch panelTab {
            case .friends:
                friendsContent
            case .online:
                onlineContent
            case .news:
                newsContent
            }
        }
        .padding(14)
        .frame(height: height, alignment: .top)
        .background(Theme.panel.opacity(0.96))
        .cornerRadius(5)
        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.panelBorder, lineWidth: 1))
    }

    private var friendsOnlineCount: Int {
        (store.friends?.friends ?? []).filter { $0.online == true }.count
    }

    private var friendsTotalCount: Int {
        store.friends?.friends.count ?? 0
    }

    @ViewBuilder
    private var friendsContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                TextField("通过昵称添加", text: $friendInput)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .foregroundColor(.white)
                    .onSubmit { submitAddFriend() }

                Button("添加") { submitAddFriend() }
                    .font(.system(size: 14, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.12))
                    .foregroundColor(.white)
                    .cornerRadius(4)
                    .buttonStyle(.plain)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    incomingSection
                    friendsSection
                    outgoingSection
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    private var incomingSection: some View {
        if let incoming = store.friends?.incoming, !incoming.isEmpty {
            sectionTitle("好友请求")
            ForEach(incoming) { e in
                friendRow(e, kind: .incoming)
            }
        }
    }

    @ViewBuilder
    private var friendsSection: some View {
        let fr = store.friends?.friends ?? []
        let incoming = store.friends?.incoming ?? []
        let outgoing = store.friends?.outgoing ?? []
        if fr.isEmpty && incoming.isEmpty && outgoing.isEmpty {
            Text("还没有好友，用上方输入昵称添加。")
                .font(.system(size: 12))
                .foregroundColor(Theme.muted)
                .padding(.top, 10)
        } else {
            if !incoming.isEmpty { sectionTitle("好友") }
            ForEach(fr) { e in
                friendRow(e, kind: .friend)
            }
        }
    }

    @ViewBuilder
    private var outgoingSection: some View {
        if let outgoing = store.friends?.outgoing, !outgoing.isEmpty {
            sectionTitle("已发送")
            ForEach(outgoing) { e in
                friendRow(e, kind: .outgoing)
            }
        }
    }

    private func sectionTitle(_ s: String) -> some View {
        Text(s)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(Theme.muted)
            .padding(.top, 8)
    }

    private enum FriendKind { case friend, incoming, outgoing }

    private func friendRow(_ e: FriendEntry, kind: FriendKind) -> some View {
        HStack(spacing: 10) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(avatarColor(e.nickname))
                    .frame(width: 34, height: 34)
                    .overlay(
                        Text(String(e.nickname.prefix(1)).uppercased())
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(hex: 0x1A1420))
                    )
                if kind == .friend {
                    Circle()
                        .fill(e.online == true ? Theme.good : Color(hex: 0x8B8798))
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(Theme.panel, lineWidth: 2))
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(e.nickname)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(statusText(e, kind))
                    .font(.system(size: 11))
                    .foregroundColor(statusColor(e, kind))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            switch kind {
            case .incoming:
                smallButton("接受") { Task { await store.acceptFriend(e.rockstarId) } }
                smallButton("拒绝") { Task { await store.removeFriend(e.rockstarId) } }
            case .friend, .outgoing:
                smallButton("取消") { Task { await store.removeFriend(e.rockstarId) } }
            }
        }
        .padding(.vertical, 4)
    }

    private func statusText(_ e: FriendEntry, _ kind: FriendKind) -> String {
        switch kind {
        case .incoming: return "想加你为好友"
        case .outgoing: return "请求已发送"
        case .friend:
            if e.inGtao == true { return "正在 GTA 在线" }
            return e.online == true ? "在线" : "离线"
        }
    }

    private func statusColor(_ e: FriendEntry, _ kind: FriendKind) -> Color {
        switch kind {
        case .incoming, .outgoing: return Theme.muted
        case .friend:
            return (e.online == true || e.inGtao == true) ? Theme.good : Theme.muted
        }
    }

    private func smallButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.88))
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.08))
                .cornerRadius(3)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var onlineContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                if store.onlinePlayers.isEmpty {
                    Text("当前没有在线玩家")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.muted)
                        .padding(.top, 8)
                }
                ForEach(Array(store.onlinePlayers.prefix(200))) { p in
                    HStack(spacing: 10) {
                        Circle().fill(Theme.good).frame(width: 8, height: 8)
                        Text(p.nickname)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        if let tag = p.clanTag, !tag.isEmpty {
                            Text("[\(tag)]")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.accent)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        Text(relativeSeen(p.lastSeen))
                            .font(.system(size: 11))
                            .foregroundColor(Theme.muted)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var newsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if store.news.isEmpty {
                    Text("暂无新闻")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.muted)
                        .padding(.top, 8)
                }
                ForEach(store.news) { n in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(n.title)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        if let c = n.content, !c.isEmpty {
                            Text(c)
                                .font(.system(size: 11))
                                .foregroundColor(Theme.muted)
                                .lineLimit(2)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Placeholder tabs
    private var placeholderBody: some View {
        VStack(spacing: 10) {
            Spacer()
            Text(tab == .story ? "故事模式" : "模组")
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(.white)
            Text(tab == .story
                 ? "故事模式由游戏本体提供，本启动器仅负责账号与联机入口。"
                 : "模组由游戏本体和外部模组库提供，本启动器暂不管理。")
                .font(.system(size: 13))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Bottom bar
    private var bottomBar: some View {
        HStack(spacing: 10) {
            Text("\(store.info?.name ?? "Gooneral Wheelchair Social Club") • \(store.info?.online ?? 0) 人在线 • \(store.info?.accounts ?? 0) 个账户")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.78))
                .lineLimit(1)
            Spacer(minLength: 8)

            bottomButton("设置", icon: "gearshape.fill", key: nil) { showSettings = true }
            bottomButton("Social Club", icon: nil, key: "Y") { showProfile = true }
            bottomButton("启动", icon: nil, key: "A") {
                Task { await store.requestGameLaunch() }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private func bottomButton(_ title: String, icon: String?, key: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let k = key {
                    Text(k)
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(Color(hex: 0x241603))
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Theme.accent))
                } else if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color.white.opacity(0.18)))
                }
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.08))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.14), lineWidth: 1))
            .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }

    @State private var friendInput = ""

    private func submitAddFriend() {
        let name = friendInput
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            toast = "请输入昵称"
            return
        }
        Task {
            let msg = await store.addFriend(name) ?? ""
            if msg == "你们已成为好友" || msg == "好友请求已发送" {
                friendInput = ""
            }
            toast = msg
            toastTask?.cancel()
            toastTask = Task {
                try? await Task.sleep(nanoseconds: 2_400_000_000)
                if !Task.isCancelled { toast = nil }
            }
        }
    }
}
