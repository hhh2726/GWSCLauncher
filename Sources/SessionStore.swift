import Foundation
import SwiftUI

@MainActor
final class SessionStore: ObservableObject {
    @Published var token: String?
    @Published var profile: Profile?
    @Published var info: ServerInfo?
    @Published var friends: FriendsResponse?
    @Published var onlinePlayers: [OnlinePlayer] = []
    @Published var news: [NewsItem] = []
    @Published var errorMessage: String?
    @Published var busy = false
    @Published var ticket: String?
    @Published var showTicket = false

    let api = APIClient()
    private let tokenKey = "gwsc.token"

    init() {
        if let saved = UserDefaults.standard.string(forKey: tokenKey), !saved.isEmpty {
            token = saved
            api.token = saved
        }
    }

    func bootstrap() async {
        await refreshInfo()
        guard token != nil else { return }
        do {
            let me: Profile = try await api.get("me")
            profile = me
            await refreshAll()
        } catch {
            logout()
        }
    }

    func refreshInfo() async {
        if let i: ServerInfo = try? await api.get("info", auth: false) {
            info = i
        }
    }

    func refreshAll() async {
        await refreshInfo()
        if let f: FriendsResponse = try? await api.get("friends") { friends = f }
        if let o: OnlineResponse = try? await api.get("online", auth: false) { onlinePlayers = o.players }
        if let n: NewsResponse = try? await api.get("news") { news = n.news }
    }

    func refreshFriends() async {
        if let f: FriendsResponse = try? await api.get("friends") { friends = f }
    }

    func login(email: String, password: String) async -> Bool {
        busy = true
        errorMessage = nil
        defer { busy = false }
        do {
            let res: LoginResponse = try await api.post("login", body: [
                "email": email,
                "password": password,
                "client": "web"
            ], auth: false)
            token = res.token
            api.token = res.token
            UserDefaults.standard.set(res.token, forKey: tokenKey)
            profile = res.profile
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func register(email: String, nickname: String, password: String, inviteCode: String) async -> Bool {
        busy = true
        errorMessage = nil
        defer { busy = false }
        do {
            let res: RegisterResponse = try await api.post("register", body: [
                "email": email,
                "nickname": nickname,
                "password": password,
                "inviteCode": inviteCode,
                "client": "web"
            ], auth: false)
            if res.pending == true || res.token == nil {
                errorMessage = res.message ?? res.title ?? "注册申请已提交，请前往官网或 Telegram 完成验证"
                return false
            }
            token = res.token
            api.token = res.token
            if let t = res.token { UserDefaults.standard.set(t, forKey: tokenKey) }
            profile = res.profile
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func logout() {
        token = nil
        profile = nil
        friends = nil
        ticket = nil
        api.token = nil
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }

    /// 添加好友，返回提示文案
    func addFriend(_ nickname: String) async -> String? {
        let name = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "请输入昵称" }
        do {
            let res: StatusResponse = try await api.post("friends", body: ["nickname": name])
            await refreshFriends()
            return res.status == "friends" ? "你们已成为好友" : "好友请求已发送"
        } catch {
            return error.localizedDescription
        }
    }

    func acceptFriend(_ id: Int) async {
        do {
            let _: StatusResponse = try await api.post("friends/\(id)/accept")
            await refreshFriends()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func removeFriend(_ id: Int) async {
        do {
            try await api.delete("friends/\(id)")
            await refreshFriends()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateNickname(_ nickname: String) async {
        do {
            let p: Profile = try await api.patch("me", body: ["nickname": nickname])
            profile = p
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func requestGameLaunch() async {
        busy = true
        errorMessage = nil
        defer { busy = false }
        do {
            let res: GameLaunchResponse = try await api.post("game-launch", body: [:])
            ticket = res.ticket
            showTicket = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
