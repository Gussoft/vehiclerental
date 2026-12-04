import SwiftUI

struct VehicleDetailView: View {
    let vehicle: VehicleDTO
    let start: Date
    let end: Date
    let agencies: [AgencyDTO]
    @State private var pickup: Int64?
    @State private var returnAgency: Int64?
    @State private var paymentMethod = "YAPE"
    @State private var reference = ""
    @State private var paymentMessage: String?
    @State private var loading = false
    @State private var error: String?
    @State private var createdRental: RentalDTO?
    @Environment(\.dismiss) private var dismiss
    private let service = RentCarService.shared
    
    private var pickupAgencies: [AgencyDTO] {
        agencies.filter { $0.id == vehicle.agencyId }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VehicleImage(category: vehicle.category, height: 270)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(vehicle.displayName).font(.title2.bold())
                        Text("\(vehicle.year ?? 0) · \(vehicle.plate)")
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer()
                    StatusPill(value: vehicle.status)
                }
                HStack(spacing: 10) {
                    SpecTile(
                        icon: "person.2",
                        value: "\(vehicle.seats ?? 0) asientos"
                    )
                    SpecTile(icon: "tag", value: vehicle.category)
                    SpecTile(
                        icon: "mappin",
                        value: vehicle.department ?? "Perú"
                    )
                }
                if let description = vehicle.description, !description.isEmpty {
                    Text(description).foregroundStyle(AppTheme.secondaryText)
                }
                HStack {
                    VStack(alignment: .leading) {
                        Text("Tarifa por día").font(.caption).foregroundStyle(
                            AppTheme.secondaryText
                        )
                        Text("S/ \(vehicle.dailyRate, specifier: "%.2f")").font(
                            .title.bold()
                        ).foregroundStyle(AppTheme.primary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Por hora").font(.caption).foregroundStyle(
                            AppTheme.secondaryText
                        )
                        Text("S/ \(vehicle.hourlyRate, specifier: "%.2f")")
                            .font(.headline)
                    }
                }
                Divider()
                Text("Datos de tu reserva").font(.headline)
                VStack(alignment: .leading, spacing: 12) {
                    LabeledContent("Recojo", value: start.displayDateTime)
                    LabeledContent("Devolución", value: end.displayDateTime)
                    Picker("Agencia de recojo", selection: $pickup) {
                        ForEach(pickupAgencies) {
                            Text("\($0.name) · \($0.department)").tag(
                                Optional($0.id)
                            )
                        }
                    }
                    Picker("Agencia de devolución", selection: $returnAgency) {
                        ForEach(agencies) {
                            Text("\($0.name) · \($0.department)").tag(
                                Optional($0.id)
                            )
                        }
                    }
                    Picker("Método de pago", selection: $paymentMethod) {
                        Text("Yape").tag("YAPE")
                        Text("Tarjeta").tag("CARD")
                        Text("Efectivo").tag("CASH")
                    }
                    Text(
                        "El pago quedará pendiente hasta su validación. No se procesa un cobro real desde esta versión."
                    ).font(.caption).foregroundStyle(AppTheme.secondaryText)
                }.padding(15).background(
                    AppTheme.background,
                    in: RoundedRectangle(cornerRadius: 15)
                )
                if let error {
                    Text(error).foregroundStyle(.red).font(.footnote)
                }
                if let createdRental {
                    Label(
                        "Reserva #\(createdRental.id) creada",
                        systemImage: "checkmark.circle.fill"
                    ).foregroundStyle(AppTheme.success).font(.headline)
                    Text("Estado: \(createdRental.status)").font(.subheadline)
                    TextField(
                        "Referencia de operación (opcional)",
                        text: $reference
                    ).textFieldStyle(.roundedBorder)
                    Button("Registrar método y referencia de pago") {
                        Task { await registerPayment() }
                    }.buttonStyle(PrimaryButtonStyle())
                    if let paymentMessage {
                        Text(paymentMessage).font(.caption).foregroundStyle(
                            AppTheme.secondaryText
                        )
                    }
                } else {
                    Button {
                        Task { await reserve() }
                    } label: {
                        if loading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Confirmar reserva")
                        }
                    }.buttonStyle(PrimaryButtonStyle()).disabled(
                        loading || pickup == nil || returnAgency == nil
                    )
                }
            }.padding(18)
        }
        .background(.white).navigationTitle("Detalle del vehículo")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            pickup = vehicle.agencyId ?? pickupAgencies.first?.id
            returnAgency = vehicle.agencyId ?? agencies.first?.id
        }
    }
    
    private func registerPayment() async {
        guard let createdRental else { return }
        loading = true
        paymentMessage = nil
        do {
            _ = try await service.pay(
                createdRental.id,
                method: paymentMethod,
                reference: reference.isEmpty ? nil : reference
            )
            paymentMessage =
                "Datos de pago registrados. La validación queda pendiente."
        } catch { paymentMessage = error.localizedDescription }
        loading = false
    }
    
    private func reserve() async {
        guard let pickup, let returnAgency else { return }
        loading = true
        error = nil
        let payload = CreateRentalPayload(
            vehicleId: vehicle.id,
            pickupAgencyId: pickup,
            returnAgencyId: returnAgency,
            startAt: Date.apiString(start),
            endAt: Date.apiString(end),
            paymentMethod: paymentMethod
        )
        do { createdRental = try await service.createRental(payload) } catch {
            self.error = error.localizedDescription
        }
        loading = false
    }
}

struct SpecTile: View {
    let icon: String
    let value: String
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(AppTheme.accent)
            Text(value).font(.caption.weight(.medium)).lineLimit(1)
        }.frame(maxWidth: .infinity).padding(12).background(
            AppTheme.background,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}
