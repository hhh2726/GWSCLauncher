import SwiftUI

enum Theme {
    static let bg = Color(red: 0.043, green: 0.035, blue: 0.071)
    static let bg2 = Color(red: 0.102, green: 0.071, blue: 0.145)
    static let panel = Color(red: 0.078, green: 0.063, blue: 0.118)
    static let panelBorder = Color.white.opacity(0.08)
    static let accent = Color(red: 0.878, green: 0.639, blue: 0.255)
    static let blue = Color(red: 0.357, green: 0.608, blue: 0.835)
    static let good = Color(red: 0.498, green: 0.82, blue: 0.651)
    static let text = Color.white.opacity(0.92)
    static let muted = Color.white.opacity(0.52)
    static let field = Color.black.opacity(0.35)
    static let danger = Color(red: 1.0, green: 0.42, blue: 0.42)
}

extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

func relativeSeen(_ iso: String?) -> String {
    guard let iso = iso, !iso.isEmpty else { return "从未上线" }
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    var date = formatter.date(from: iso)
    if date == nil {
        let f2 = ISO8601DateFormatter()
        date = f2.date(from: iso)
    }
    guard let d = date else { return "从未上线" }
    let seconds = Int(Date().timeIntervalSince(d))
    if seconds < 60 { return "刚刚在线" }
    if seconds < 3600 { return "\(seconds / 60) 分钟前在线" }
    if seconds < 86400 { return "\(seconds / 3600) 小时前在线" }
    return "\(seconds / 86400) 天前在线"
}

func avatarColor(_ nickname: String) -> Color {
    let palette: [Color] = [
        Color(hex: 0xE06AA8), Color(hex: 0x7ED321), Color(hex: 0xE8D44D),
        Color(hex: 0x7AA7E8), Color(hex: 0xE8845C), Color(hex: 0x9B7AE8),
        Color(hex: 0x5CC9B6)
    ]
    let sum = nickname.unicodeScalars.reduce(0) { ($0 + Int($1.value)) % 9973 }
    return palette[sum % palette.count]
}
