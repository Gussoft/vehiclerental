import Combine
import Foundation

final class APIClient {
    static let shared = APIClient()
    private let tokenStore = TokenStore()
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private init() {}

    var baseURL: URL {
        let raw = UserDefaults.standard.string(forKey: "apiBaseURL") ?? "http://localhost:8080"
        return URL(
            string: raw.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        ) ?? URL(string: "http://localhost:8080")!
    }

    func setToken(_ token: String?) {
        if let token {
            tokenStore.save(token)
        } else {
            tokenStore.clear()
        }
    }

    func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: Encodable? = nil,
        response: T.Type = T.self
    ) async throws -> T {
        let data = try await rawRequest(path, method: method, body: body)
        do { return try decoder.decode(T.self, from: data) } catch {
            throw APIClientError.decoding(
                "No se pudo interpretar la respuesta del servidor."
            )
        }
    }

    func requestVoid(
        _ path: String,
        method: String = "POST",
        body: Encodable? = nil
    ) async throws {
        _ = try await rawRequest(path, method: method, body: body)
    }

    func download(_ path: String) async throws -> Data {
        try await rawRequest(
            path,
            method: "GET",
            body: nil,
            accept: "application/pdf"
        )
    }

    private func rawRequest(
        _ path: String,
        method: String,
        body: Encodable?,
        accept: String = "application/json"
    ) async throws -> Data {
        guard let url = URL(string: path, relativeTo: baseURL)?.absoluteURL
        else { throw APIClientError.network("URL de API inválida.") }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 30
        request.setValue(accept, forHTTPHeaderField: "Accept")
        if let token = tokenStore.read() {
            request.setValue(
                "Bearer \(token)",
                forHTTPHeaderField: "Authorization"
            )
        }
        if let body {
            request.setValue(
                "application/json",
                forHTTPHeaderField: "Content-Type"
            )
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIClientError.network("Respuesta inválida del servidor.")
        }
        guard (200..<300).contains(http.statusCode) else {
            let payload = try? decoder.decode(APIErrorDTO.self, from: data)
            throw APIClientError.server(
                payload?.message ?? payload?.error
                    ?? "Error HTTP \(http.statusCode)."
            )
        }
        return data
    }
}

private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void
    init(_ value: Encodable) { encodeClosure = value.encode }
    func encode(to encoder: Encoder) throws { try encodeClosure(encoder) }
}

enum APIClientError: LocalizedError {
    case network(String)
    case server(String)
    case decoding(String)
    var errorDescription: String? {
        switch self {
        case .network(let s), .server(let s), .decoding(let s): return s
        }
    }
}

@MainActor final class SessionStore: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var role = "ROLE_USUARIO"
    @Published private(set) var user: UserDTO?
    @Published var alertMessage: String?
    private let api = APIClient.shared
    private let tokenStore = TokenStore()

    init() {
        if tokenStore.read() != nil {
            isAuthenticated = true
            Task { await refreshProfile() }
        }
    }
    var isAdmin: Bool { role == "ROLE_ADMIN" }
    
    func login(email: String, password: String) async throws {
        let result: AuthResponse =
        try await api.request(
            "/api/auth/login",
            method: "POST",
            body: LoginPayload(email: email, password: password)
        )
        api.setToken(result.token)
        role = result.role
        isAuthenticated = true
        await refreshProfile()
    }
    
    func register(_ payload: RegisterPayload) async throws {
        let result: AuthResponse =
        try await api.request(
            "/api/auth/register",
            method: "POST",
            body: payload
        )
        api.setToken(result.token)
        role = result.role
        isAuthenticated = true
        await refreshProfile()
    }
    
    func refreshProfile() async {
        do {
            let value: UserDTO = try await api.request("/api/users/me")
            user = value
            role = value.role
        } catch { if tokenStore.read() == nil { isAuthenticated = false } }
    }
    
    func logout() {
        api.setToken(nil)
        user = nil
        role = "ROLE_USUARIO"
        isAuthenticated = false
    }
}
