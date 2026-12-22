import Foundation

struct ServerInfo: Codable {
    let name: String
    let registration: Bool?
    let registrationMode: String?
    let inviteRequired: Bool?
    let telegramVerification: Bool?
    let accounts: Int
    let online: Int
}

struct Profile: Codable {
    let rockstarId: Int
    let nickname: String
    let email: String?
    let bio: String?
    let avatar: String?
    let crewTag: String?
    let admin: Bool?
}

struct LoginResponse: Codable {
    let token: String
    let profile: Profile?
}

struct RegisterResponse: Codable {
    let token: String?
    let profile: Profile?
    let pending: Bool?
    let title: String?
    let message: String?
}

struct FriendEntry: Codable, Identifiable {
    let rockstarId: Int
    let nickname: String
    let online: Bool?
    let inGtao: Bool?
    let achievements: Int?
    let avatar: String?
    var id: Int { rockstarId }
}

struct FriendsResponse: Codable {
    let friends: [FriendEntry]
    let incoming: [FriendEntry]
    let outgoing: [FriendEntry]
}

struct OnlinePlayer: Codable, Identifiable {
    let rockstarId: Int
    let nickname: String
    let clanTag: String?
    let lastSeen: String?
    var id: Int { rockstarId }
}

struct OnlineResponse: Codable {
    let players: [OnlinePlayer]
}

struct NewsItem: Codable, Identifiable {
    let title: String
    let content: String?
    let startsAt: String?
    var id: String { title + (startsAt ?? "") }
}

struct NewsResponse: Codable {
    let news: [NewsItem]
}

struct GameLaunchResponse: Codable {
    let ticket: String
}

struct StatusResponse: Codable {
    let status: String?
}

struct EmptyResponse: Codable {
    init() {}
}
