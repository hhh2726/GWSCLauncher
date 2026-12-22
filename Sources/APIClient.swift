import Foundation

struct APIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

final class APIClient {
    static let base = URL(string: "https://roscaelifer.thevakhovske.eu.org/gwsc/api")!
    var token: String?

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 40
        return URLSession(configuration: config)
    }()

    private func makeURL(_ path: String) -> URL {
        var url = APIClient.base
        for comp in path.split(separator: "/") {
            url.appendPathComponent(String(comp))
        }
        return url
    }

    func send(_ path: String, method: String = "GET", body: [String: Any]? = nil, auth: Bool = true) async throws -> Data {
        var req = URLRequest(url: makeURL(path))
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if auth, let token = token, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let msg = obj["error"] as? String, !msg.isEmpty {
                throw APIError(message: msg)
            }
            throw APIError(message: "请求失败 (HTTP \(http.statusCode))")
        }
        return data
    }

    func get<T: Decodable>(_ path: String, as type: T.Type = T.self, auth: Bool = true) async throws -> T {
        let data = try await send(path, method: "GET", body: nil, auth: auth)
        return try decode(T.self, from: data)
    }

    func post<T: Decodable>(_ path: String, body: [String: Any] = [:], as type: T.Type = T.self, auth: Bool = true) async throws -> T {
        let data = try await send(path, method: "POST", body: body, auth: auth)
        return try decode(T.self, from: data)
    }

    func patch<T: Decodable>(_ path: String, body: [String: Any], as type: T.Type = T.self) async throws -> T {
        let data = try await send(path, method: "PATCH", body: body, auth: true)
        return try decode(T.self, from: data)
    }

    func delete(_ path: String) async throws {
        let data = try await send(path, method: "DELETE", body: nil, auth: true)
        if !data.isEmpty { _ = try? JSONSerialization.jsonObject(with: data) }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        if T.self == EmptyResponse.self, data.isEmpty || data.count <= 2 {
            return EmptyResponse() as! T
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError(message: "服务器返回格式异常")
        }
    }
}
