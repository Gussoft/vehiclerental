import Foundation

struct AuthResponse: Decodable {
    let token: String
    let tokenType: String
    let role: String
}
struct UserDTO: Codable, Identifiable {
    let id: Int64
    var email: String
    var role: String
    var documentType: String?
    var documentNumber: String?
    var firstName: String
    var lastName: String
    var phone: String?
    var address: String?
    var enabled: Bool?
    var createdAt: String?
    var fullName: String { "\(firstName) \(lastName)" }
}

struct AgencyDTO: Codable, Identifiable {
    let id: Int64
    var name: String
    var department: String
    var province: String?
    var address: String?
    var phone: String?
    var active: Bool
}

struct VehicleDTO: Codable, Identifiable {
    let id: Int64
    var plate: String
    var brand: String
    var model: String
    var year: Int?
    var category: String
    var seats: Int?
    var hourlyRate: Double
    var dailyRate: Double
    var status: String
    var agencyId: Int64?
    var agencyName: String?
    var department: String?
    var description: String?
    var displayName: String { "\(brand) \(model)" }
}

struct RentalDTO: Codable, Identifiable {
    let id: Int64
    var vehicleId: Int64?
    var vehicle: String?
    var plate: String?
    var userId: Int64?
    var customer: String?
    var pickupAgencyId: Int64?
    var pickupAgency: String?
    var returnAgencyId: Int64?
    var returnAgency: String?
    var startAt: String
    var endAt: String
    var total: Double
    var status: String
    var createdAt: String?
    var returnedAt: String?
}

struct PaymentDTO: Codable, Identifiable {
    let id: Int64
    var rentalId: Int64
    var method: String
    var status: String
    var amount: Double
    var operationReference: String?
    var paidAt: String?
}

struct APIErrorDTO: Decodable {
    var message: String?
    var error: String?
}

struct RegisterPayload: Encodable {
    var email: String
    var password: String
    var documentType: String
    var documentNumber: String
    var firstName: String
    var lastName: String
    var phone: String?
    var address: String?
}

struct LoginPayload: Encodable {
    var email: String
    var password: String
}

struct UpdateProfilePayload: Encodable {
    var email: String? = nil
    var firstName: String
    var lastName: String
    var phone: String?
    var address: String?
    var enabled: Bool? = nil
}

struct CreateRentalPayload: Encodable {
    var vehicleId: Int64
    var pickupAgencyId: Int64
    var returnAgencyId: Int64
    var startAt: String
    var endAt: String
    var paymentMethod: String
}

struct PaymentPayload: Encodable {
    var method: String
    var operationReference: String?
}

struct VehiclePayload: Encodable {
    var plate: String
    var brand: String
    var model: String
    var year: Int
    var category: String
    var seats: Int
    var hourlyRate: Double
    var dailyRate: Double
    var currentAgencyId: Int64
    var description: String?
    var status: String?
}

struct RatePayload: Encodable {
    var hourlyRate: Double
    var dailyRate: Double
}

struct AgencyPayload: Encodable {
    var name: String
    var department: String
    var province: String?
    var address: String?
    var phone: String?
    var active: Bool
}

struct AdminUserPayload: Encodable {
    var email: String?
    var firstName: String
    var lastName: String
    var phone: String?
    var address: String?
    var enabled: Bool?
}

struct CreateAdminPayload: Encodable {
    var email: String
    var password: String
    var documentType: String
    var documentNumber: String
    var firstName: String
    var lastName: String
    var phone: String?
    var address: String?
}
