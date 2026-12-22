import SwiftUI

struct LoginView: View {
    @EnvironmentObject var store: SessionStore
    @State private var email = ""
    @State private var password = ""
    @State private var nickname = ""
    @State private var inviteCode = ""
    @State private var isRegister = false

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Spacer(minLength: 28)

                    Text("GWSC 启动器")
                        .font(.system(size: 34, weight: .heavy))
                        .foregroundColor(.white)
                    Text("Gooneral Wheelchair Social Club")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.accent)
                    serverLine

                    Picker("", selection: $isRegister) {
                        Text("登录").tag(false)
                        Text("注册").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 320)

                    input("邮箱", text: $email, secure: false)
                    if isRegister {
                        input("昵称", text: $nickname, secure: false)
                    }
                    input("密码", text: $password, secure: true)
                    if isRegister && store.info?.inviteRequired == true {
                        input("邀请码", text: $inviteCode, secure: false)
                    }

                    if let err = store.errorMessage {
                        Text(err)
                            .font(.system(size: 13))
                            .foregroundColor(Theme.danger)
                            .frame(maxWidth: 320, alignment: .leading)
                    }

                    Button(action: submit) {
                        HStack(spacing: 8) {
                            if store.busy { ProgressView().tint(Color(hex: 0x241603)) }
                            Text(store.busy ? "请稍候…" : (isRegister ? "注册并登录" : "登录"))
                                .font(.system(size: 17, weight: .bold))
                        }
                        .frame(maxWidth: 320)
                        .padding(.vertical, 13)
                        .background(Theme.accent)
                        .foregroundColor(Color(hex: 0x241603))
                        .cornerRadius(8)
                    }
                    .disabled(store.busy)

                    Text("凭据直接提交至 GWSC 官方接口：\(APIClient.base.absoluteString)")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.muted)

                    Spacer(minLength: 28)
                }
                .padding(.horizontal, 32)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var serverLine: some View {
        HStack(spacing: 8) {
            Circle().fill(Theme.good).frame(width: 8, height: 8)
            if let i = store.info {
                Text("\(i.name) · \(i.online) 人在线 · \(i.accounts) 个账户")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
            } else {
                Text("正在获取服务器状态…")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
            }
        }
    }

    private func input(_ title: String, text: Binding<String>, secure: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 12)).foregroundColor(Theme.muted)
            Group {
                if secure {
                    SecureField(title, text: text)
                } else {
                    TextField(title, text: text)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(title == "邮箱" ? .emailAddress : .default)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(Theme.field)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.16), lineWidth: 1))
            .foregroundColor(.white)
            .frame(maxWidth: 320)
        }
    }

    private func submit() {
        Task {
            if isRegister {
                _ = await store.register(email: email, nickname: nickname, password: password, inviteCode: inviteCode)
            } else {
                _ = await store.login(email: email, password: password)
            }
        }
    }
}
