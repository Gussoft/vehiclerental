import SwiftUI

struct MyRentalsView: View {
    @State private var rentals: [RentalDTO] = []
    @State private var loading = false
    @State private var error: String?
    private let service = RentCarService.shared
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Group {
                    if loading {
                        ProgressView("Cargando tus alquileres...")
                    } else if let error {
                        ContentUnavailableView(
                            "No se pudo cargar",
                            systemImage: "wifi.exclamationmark",
                            description: Text(error)
                        )
                    } else if rentals.isEmpty {
                        ContentUnavailableView(
                            "Aún no tienes alquileres",
                            systemImage: "calendar.badge.plus",
                            description: Text(
                                "Cuando reserves un vehículo, aparecerá aquí."
                            )
                        )
                    } else {
                        List(rentals) { rental in
                            NavigationLink {
                                RentalDetailView(rental: rental)
                            } label: {
                                RentalRow(rental: rental)
                            }.listRowBackground(Color.white)
                        }.scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Mis alquileres")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task { await load() }
        }
    }
    
    private func load() async {
        loading = true
        error = nil
        do { rentals = try await service.myRentals() } catch {
            self.error = error.localizedDescription
        }
        loading = false
    }
}

struct RentalRow: View {
    let rental: RentalDTO
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "car.side.fill").font(.title2).foregroundStyle(
                AppTheme.primary
            ).frame(width: 52, height: 52).background(
                AppTheme.background,
                in: RoundedRectangle(cornerRadius: 13)
            )
            VStack(alignment: .leading, spacing: 5) {
                Text(rental.vehicle ?? "Vehículo").font(.headline)
                    .foregroundStyle(AppTheme.primary)
                Text(
                    "Reserva #\(rental.id) · \(rental.startAt.replacingOccurrences(of: "T", with: " "))"
                ).font(.caption).foregroundStyle(AppTheme.secondaryText)
                Text("S/ \(rental.total, specifier: "%.2f")").font(
                    .subheadline.weight(.semibold)
                )
            }
            Spacer()
            StatusPill(value: rental.status)
        }.padding(.vertical, 5)
    }
}

struct RentalDetailView: View {
    let rental: RentalDTO
    @State private var current: RentalDTO
    @State private var message: String?
    @State private var voucherURL: URL?
    @State private var loading = false
    @State private var showCancelConfirmation = false
    private let service = RentCarService.shared
    init(rental: RentalDTO) {
        self.rental = rental
        _current = State(initialValue: rental)
    }
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(current.vehicle ?? "Vehículo").font(.title2.bold())
                    Text("Reserva #\(current.id)").foregroundStyle(
                        AppTheme.secondaryText
                    )
                    StatusPill(value: current.status)
                    Text("S/ \(current.total, specifier: "%.2f")").font(
                        .title.bold()
                    ).foregroundStyle(AppTheme.primary)
                }.padding(.vertical, 8)
            }
            Section("Itinerario") {
                LabeledContent("Recojo", value: current.pickupAgency ?? "—")
                LabeledContent("Devolución", value: current.returnAgency ?? "—")
                LabeledContent(
                    "Desde",
                    value: current.startAt.replacingOccurrences(
                        of: "T",
                        with: " "
                    )
                )
                LabeledContent(
                    "Hasta",
                    value: current.endAt.replacingOccurrences(
                        of: "T",
                        with: " "
                    )
                )
            }
            Section("Acciones") {
                if current.status == "PENDING_PAYMENT"
                    || current.status == "CONFIRMED"
                {
                    Button {
                        showCancelConfirmation = true
                    } label: {
                        Label("Cancelar reserva", systemImage: "xmark.circle")
                    }
                    .buttonStyle(.bordered).controlSize(.large)
                }
                Button {
                    Task { await makeVoucher() }
                } label: {
                    if loading {
                        ProgressView()
                    } else {
                        Label("Descargar voucher PDF", systemImage: "doc.pdf")
                    }
                }
                if let voucherURL {
                    ShareLink(item: voucherURL) {
                        Label(
                            "Compartir voucher",
                            systemImage: "square.and.arrow.up"
                        )
                    }
                }
                if let message {
                    Text(message).font(.footnote).foregroundStyle(
                        AppTheme.secondaryText
                    )
                }
            }
        }.navigationTitle("Detalle de reserva").navigationBarTitleDisplayMode(
            .inline
        )
        .confirmationDialog(
            "¿Cancelar esta reserva?",
            isPresented: $showCancelConfirmation,
            titleVisibility: .visible
        ) {
            Button("Sí, cancelar reserva", role: .destructive) {
                Task { await cancel() }
            }
            Button("Volver", role: .cancel) {}
        } message: {
            Text("Esta acción no se puede deshacer desde la aplicación.")
        }
    }
    
    private func cancel() async {
        do {
            current = try await service.cancel(current.id)
            message = "Reserva cancelada."
        } catch { message = error.localizedDescription }
    }
    
    private func makeVoucher() async {
        loading = true
        defer { loading = false }
        do {
            let data = try await service.voucher(current.id)
            let url = FileManager.default.temporaryDirectory.appending(
                path: "voucher-\(current.id).pdf"
            )
            try data.write(to: url, options: .atomic)
            voucherURL = url
        } catch { message = error.localizedDescription }
    }
}
