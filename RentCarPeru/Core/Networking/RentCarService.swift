import Foundation

final class RentCarService {
    
    static let shared = RentCarService()
    private let api = APIClient.shared
    private init() {}
    
    func agencies(department: String? = nil) async throws -> [AgencyDTO] {
        let path =
            department.map {
                "/api/agencies?department=\($0.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? $0)"
            } ?? "/api/agencies"
        return try await api.request(path)
    }
    
    func available(department: String, start: Date, end: Date) async throws
        -> [VehicleDTO]
    {
        var c = URLComponents()
        c.path = "/api/vehicles/available"
        c.queryItems = [
            URLQueryItem(name: "department", value: department),
            URLQueryItem(name: "startAt", value: Date.apiString(start)),
            URLQueryItem(name: "endAt", value: Date.apiString(end)),
        ]
        return try await api.request(c.string ?? c.path)
    }
    
    func myRentals() async throws -> [RentalDTO] {
        try await api.request("/api/rentals/mine")
    }
    
    func rental(_ id: Int64) async throws -> RentalDTO {
        try await api.request("/api/rentals/\(id)")
    }
    
    func createRental(_ payload: CreateRentalPayload) async throws
        -> RentalDTO
    {
        try await api.request("/api/rentals", method: "POST", body: payload)
    }
    
    func pay(_ id: Int64, method: String, reference: String?) async throws
        -> PaymentDTO
    {
        try await api.request(
            "/api/rentals/\(id)/payment",
            method: "POST",
            body: PaymentPayload(method: method, operationReference: reference)
        )
    }
    
    func cancel(_ id: Int64) async throws -> RentalDTO {
        try await api.request("/api/rentals/\(id)/cancel", method: "POST")
    }
    
    func profile() async throws -> UserDTO {
        try await api.request("/api/users/me")
    }
    
    func updateProfile(_ payload: UpdateProfilePayload) async throws
        -> UserDTO
    {
        try await api.request("/api/users/me", method: "PUT", body: payload)
    }
    
    func voucher(_ id: Int64) async throws -> Data {
        try await api.download("/api/rentals/\(id)/voucher")
    }

    // Administración
    func adminVehicles() async throws -> [VehicleDTO] {
        try await api.request("/api/admin/vehicles")
    }
    
    func createVehicle(_ p: VehiclePayload) async throws -> VehicleDTO {
        try await api.request("/api/admin/vehicles", method: "POST", body: p)
    }
    
    func updateVehicle(_ id: Int64, _ p: VehiclePayload) async throws
        -> VehicleDTO
    {
        try await api.request(
            "/api/admin/vehicles/\(id)",
            method: "PUT",
            body: p
        )
    }
    
    func updateRates(_ id: Int64, _ p: RatePayload) async throws -> VehicleDTO {
        try await api.request(
            "/api/admin/vehicles/\(id)/rates",
            method: "PATCH",
            body: p
        )
    }
    
    func deactivateVehicle(_ id: Int64) async throws {
        try await api.requestVoid("/api/admin/vehicles/\(id)", method: "DELETE")
    }
    
    func adminAgencies() async throws -> [AgencyDTO] {
        try await api.request("/api/admin/agencies")
    }
    
    func createAgency(_ p: AgencyPayload) async throws -> AgencyDTO {
        try await api.request("/api/admin/agencies", method: "POST", body: p)
    }
    
    func updateAgency(_ id: Int64, _ p: AgencyPayload) async throws -> AgencyDTO
    {
        try await api.request(
            "/api/admin/agencies/\(id)",
            method: "PUT",
            body: p
        )
    }
    
    func deactivateAgency(_ id: Int64) async throws {
        try await api.requestVoid("/api/admin/agencies/\(id)", method: "DELETE")
    }
    
    func adminUsers() async throws -> [UserDTO] {
        try await api.request("/api/admin/users")
    }
    
    func updateUser(_ id: Int64, _ p: AdminUserPayload) async throws
    -> UserDTO
    {
        try await api.request("/api/admin/users/\(id)", method: "PUT", body: p)
    }
    
    func createAdmin(_ p: CreateAdminPayload) async throws -> UserDTO {
        try await api.request("/api/admin/users/admin", method: "POST", body: p)
    }
    
    func adminRentals() async throws -> [RentalDTO] {
        try await api.request("/api/admin/rentals")
    }
    
    func adminPayments() async throws -> [PaymentDTO] {
        try await api.request("/api/admin/payments")
    }
    
    func confirmPayment(_ rentalId: Int64, reference: String?) async throws
        -> PaymentDTO
    {
        var c = URLComponents()
        c.path = "/api/admin/payments/\(rentalId)/confirm"
        if let reference, !reference.isEmpty {
            c.queryItems = [URLQueryItem(name: "reference", value: reference)]
        }
        return try await api.request(c.string ?? c.path, method: "POST")
    }
    
    func failPayment(_ rentalId: Int64) async throws {
        try await api.requestVoid("/api/admin/payments/\(rentalId)/fail")
    }
    
    func pickup(_ id: Int64) async throws -> RentalDTO {
        try await api.request("/api/admin/rentals/\(id)/pickup", method: "POST")
    }
    
    func returnVehicle(_ id: Int64) async throws -> RentalDTO {
        try await api.request("/api/admin/rentals/\(id)/return", method: "POST")
    }
    
    func adminCancel(_ id: Int64) async throws -> RentalDTO {
        try await api.request("/api/admin/rentals/\(id)/cancel", method: "POST")
    }
}

extension Date {
    static func apiString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return f.string(from: date)
    }
    
    var displayDateTime: String {
        formatted(date: .abbreviated, time: .shortened)
    }
}
