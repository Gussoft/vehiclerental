import SwiftUI

struct AdminDashboardView: View {
    
    @State private var section = "Reservas"
    private let sections = [
        "Reservas", "Pagos", "Vehículos", "Agencias", "Usuarios",
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sections, id: \.self) { item in
                            Button(item) { section = item }.font(
                                .subheadline.weight(.semibold)
                            ).padding(.horizontal, 14).padding(.vertical, 10)
                                .foregroundStyle(
                                    section == item ? .white : AppTheme.primary
                                ).background(
                                    section == item
                                        ? AppTheme.primary
                                        : AppTheme.background,
                                    in: Capsule()
                                )
                        }
                    }.padding()
                }
                Group {
                    switch section {
                    case "Pagos": AdminPaymentsView()
                    case "Vehículos": AdminVehiclesView()
                    case "Agencias": AdminAgenciesView()
                    case "Usuarios": AdminUsersView()
                    default: AdminRentalsView()
                    }
                }
            }
            .background(AppTheme.background).navigationTitle("Administración")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct AdminRentalsView: View {
    @State private var items: [RentalDTO] = []
    @State private var error: String?
    @State private var selectedRental: RentalDTO?
    @State private var pendingAction: RentalAction?
    private let service = RentCarService.shared

    private enum RentalAction: String, Identifiable {
        case cancel, pickup, returnVehicle
        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if let error {
                    ContentUnavailableView(
                        "No se pudieron cargar las reservas",
                        systemImage: "wifi.exclamationmark",
                        description: Text(error)
                    )
                }
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Reserva #\(item.id)").font(.headline)
                                .foregroundStyle(AppTheme.primary)
                            Spacer()
                            StatusPill(value: item.status)
                        }
                        Text(
                            "\(item.customer ?? "Cliente") · \(item.vehicle ?? "Vehículo")"
                        )
                        .font(.subheadline).foregroundStyle(
                            AppTheme.secondaryText
                        )
                        Text("\(item.startAt) → \(item.endAt)")
                            .font(.caption).foregroundStyle(
                                AppTheme.secondaryText
                            )
                        Text("S/ \(item.total, specifier: "%.2f")")
                            .font(.title3.bold()).foregroundStyle(
                                AppTheme.primary
                            )
                        HStack(spacing: 12) {
                            if item.status == "CONFIRMED" {
                                actionButton(
                                    "Registrar recojo",
                                    icon: "key.fill",
                                    prominent: true
                                ) {
                                    selectedRental = item
                                    pendingAction = .pickup
                                }
                            }
                            if item.status == "ACTIVE" {
                                actionButton(
                                    "Registrar devolución",
                                    icon: "checkmark.circle",
                                    prominent: true
                                ) {
                                    selectedRental = item
                                    pendingAction = .returnVehicle
                                }
                            }
                            if item.status == "PENDING_PAYMENT"
                                || item.status == "CONFIRMED"
                            {
                                actionButton(
                                    "Cancelar",
                                    icon: "xmark.circle",
                                    prominent: false
                                ) {
                                    selectedRental = item
                                    pendingAction = .cancel
                                }
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .padding(16)
        }
        .background(AppTheme.background)
        .refreshable { await load() }
        .task { await load() }
        .confirmationDialog(
            dialogTitle,
            isPresented: Binding(
                get: { pendingAction != nil },
                set: { if !$0 { pendingAction = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button(
                dialogButtonTitle,
                role: pendingAction == .cancel ? .destructive : nil
            ) {
                guard let selectedRental, let pendingAction else { return }
                Task { await perform(pendingAction, rental: selectedRental) }
            }
            Button("Volver", role: .cancel) { pendingAction = nil }
        } message: {
            Text(dialogMessage)
        }
    }

    private var dialogTitle: String {
        switch pendingAction {
        case .cancel: "¿Cancelar esta reserva?"
        case .pickup: "¿Registrar el recojo?"
        case .returnVehicle: "¿Registrar la devolución?"
        case .none: "Confirmar acción"
        }
    }
    
    private var dialogButtonTitle: String {
        switch pendingAction {
        case .cancel: "Sí, cancelar reserva"
        case .pickup: "Confirmar recojo"
        case .returnVehicle: "Confirmar devolución"
        case .none: "Continuar"
        }
    }
    
    private var dialogMessage: String {
        pendingAction == .cancel
            ? "Esta acción cambiará el estado de la reserva y no se puede deshacer desde la app."
            : "Verifica que la operación corresponda a esta reserva."
    }

    private func actionButton(
        _ title: String,
        icon: String,
        prominent: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 8)
        }
        .buttonStyle(.borderedProminent)
        .tint(prominent ? AppTheme.secondary : AppTheme.surface)
        .foregroundStyle(prominent ? .white : AppTheme.primary)
        .controlSize(.large)
    }

    private func load() async {
        do {
            items = try await service.adminRentals()
            error = nil
        } catch { self.error = error.localizedDescription }
    }
    
    private func perform(_ action: RentalAction, rental: RentalDTO) async {
        do {
            switch action {
            case .cancel: _ = try await service.adminCancel(rental.id)
            case .pickup: _ = try await service.pickup(rental.id)
            case .returnVehicle: _ = try await service.returnVehicle(rental.id)
            }
            pendingAction = nil
            await load()
        } catch { self.error = error.localizedDescription }
    }
}

struct AdminPaymentsView: View {
    
    @State private var items: [PaymentDTO] = []
    @State private var error: String?
    @State private var selectedPayment: PaymentDTO?
    @State private var pendingAction: PaymentAction?
    @State private var reference = ""
    private let service = RentCarService.shared

    private enum PaymentAction { case confirm, fail }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if let error {
                    ContentUnavailableView(
                        "No se pudieron cargar los pagos",
                        systemImage: "wifi.exclamationmark",
                        description: Text(error)
                    )
                }
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Pago · Reserva #\(item.rentalId)").font(
                                .headline
                            ).foregroundStyle(AppTheme.primary)
                            Spacer()
                            StatusPill(value: item.status)
                        }
                        Text(
                            "\(item.method) · S/ \(item.amount, specifier: "%.2f")"
                        )
                        .font(.subheadline).foregroundStyle(
                            AppTheme.secondaryText
                        )
                        if let ref = item.operationReference, !ref.isEmpty {
                            Text("Referencia: \(ref)").font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        if item.status == "PENDING" {
                            HStack(spacing: 14) {
                                Button {
                                    selectedPayment = item
                                    reference = item.operationReference ?? ""
                                    pendingAction = .confirm
                                } label: {
                                    Label(
                                        "Confirmar pago",
                                        systemImage: "checkmark.circle.fill"
                                    )
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                }
                                .buttonStyle(.borderedProminent).tint(
                                    AppTheme.secondary
                                ).controlSize(.large)

                                Button {
                                    selectedPayment = item
                                    pendingAction = .fail
                                } label: {
                                    Label(
                                        "Marcar fallido",
                                        systemImage: "xmark.circle"
                                    )
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                }
                                .buttonStyle(.bordered).tint(AppTheme.primary)
                                .controlSize(.large)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .padding(16)
        }
        .background(AppTheme.background)
        .refreshable { await load() }
        .task { await load() }
        .confirmationDialog(
            paymentDialogTitle,
            isPresented: Binding(
                get: { pendingAction != nil },
                set: { if !$0 { pendingAction = nil } }
            ),
            titleVisibility: .visible
        ) {
            if pendingAction == .confirm {
                Button("Confirmar pago") {
                    guard let payment = selectedPayment else { return }
                    Task { await confirm(payment) }
                }
            } else if pendingAction == .fail {
                Button("Sí, marcar como fallido", role: .destructive) {
                    guard let payment = selectedPayment else { return }
                    Task { await fail(payment) }
                }
            }
            Button("Volver", role: .cancel) { pendingAction = nil }
        } message: {
            Text(
                pendingAction == .fail
                    ? "El pago quedará FAILED y la reserva será CANCELLED. Usa esta opción solo si verificaste que el pago no se realizó."
                    : "Se marcará el pago como PAID y la reserva como CONFIRMED."
            )
        }
    }

    private var paymentDialogTitle: String {
        pendingAction == .fail
            ? "¿Marcar el pago como fallido?"
            : "¿Confirmar que recibiste el pago?"
    }
    
    private func load() async {
        do {
            items = try await service.adminPayments()
            error = nil
        } catch { self.error = error.localizedDescription }
    }
    
    private func confirm(_ payment: PaymentDTO) async {
        do {
            _ = try await service.confirmPayment(
                payment.rentalId,
                reference: reference.isEmpty ? nil : reference
            )
            pendingAction = nil
            await load()
        } catch { self.error = error.localizedDescription }
    }
    
    private func fail(_ payment: PaymentDTO) async {
        do {
            try await service.failPayment(payment.rentalId)
            pendingAction = nil
            await load()
        } catch { self.error = error.localizedDescription }
    }
}

struct AdminVehiclesView: View {
    
    @State private var items: [VehicleDTO] = []
    @State private var agencies: [AgencyDTO] = []
    @State private var showCreate = false
    @State private var error: String?
    private let service = RentCarService.shared
    
    var body: some View {
        List {
            if let error { Text(error).foregroundStyle(.red) }
            ForEach(items) { item in
                NavigationLink {
                    AdminVehicleEditorView(vehicle: item, agencies: agencies) {
                        await load()
                    }
                } label: {
                    HStack(spacing: 12) {
                        VehicleImage(category: item.category, height: 65).frame(
                            width: 95
                        ).clipShape(RoundedRectangle(cornerRadius: 9))
                        VStack(alignment: .leading) {
                            Text(item.displayName).font(.headline)
                            Text("\(item.plate) · \(item.status)").font(
                                .caption
                            ).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }.listStyle(.plain).overlay(alignment: .bottomTrailing) {
            Button {
                showCreate = true
            } label: {
                Image(systemName: "plus").font(.title2.bold()).foregroundStyle(
                    .white
                ).frame(width: 54, height: 54).background(
                    AppTheme.accent,
                    in: Circle()
                ).shadow(radius: 5)
            }.padding(20)
        }
        .sheet(isPresented: $showCreate) {
            AdminVehicleEditorView(vehicle: nil, agencies: agencies) {
                await load()
            }
        }
        .refreshable { await load() }.task { await load() }
    }
    private func load() async {
        do {
            async let v = service.adminVehicles()
            async let a = service.adminAgencies()
            items = try await v
            agencies = try await a
            error = nil
        } catch { self.error = error.localizedDescription }
    }
}

struct AdminVehicleEditorView: View {
    
    let vehicle: VehicleDTO?
    let agencies: [AgencyDTO]
    let onSave: () async -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var plate = ""
    @State private var brand = ""
    @State private var model = ""
    @State private var year = "2024"
    @State private var category = "AUTO"
    @State private var seats = "5"
    @State private var hourly = "15"
    @State private var daily = "100"
    @State private var agencyId: Int64?
    @State private var description = ""
    @State private var status = "AVAILABLE"
    @State private var message: String?
    private let service = RentCarService.shared
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Vehículo") {
                    TextField("Placa", text: $plate)
                        .textInputAutocapitalization(.characters)
                    TextField("Marca", text: $brand)
                    TextField("Modelo", text: $model)
                    TextField("Año", text: $year).keyboardType(.numberPad)
                    Picker("Categoría", selection: $category) {
                        Text("Auto").tag("AUTO")
                        Text("Camioneta").tag("CAMIONETA")
                    }
                    TextField("Asientos", text: $seats).keyboardType(.numberPad)
                    TextField("Descripción", text: $description)
                    Picker("Estado", selection: $status) {
                        ForEach(
                            ["AVAILABLE", "MAINTENANCE", "INACTIVE"],
                            id: \.self
                        ) { Text($0).tag($0) }
                    }
                }
                Section("Tarifas") {
                    TextField("Tarifa por hora (S/)", text: $hourly)
                        .keyboardType(.decimalPad)
                    TextField("Tarifa por día (S/)", text: $daily).keyboardType(
                        .decimalPad
                    )
                }
                Section("Agencia actual") {
                    Picker("Agencia", selection: $agencyId) {
                        ForEach(agencies) {
                            Text("\($0.name) · \($0.department)").tag(
                                Optional($0.id)
                            )
                        }
                    }
                }
                if let message { Text(message).foregroundStyle(.red) }
                Button("Guardar vehículo") { Task { await save() } }
                if let vehicle {
                    Button("Desactivar vehículo", role: .destructive) {
                        Task {
                            do {
                                try await service.deactivateVehicle(vehicle.id)
                                await onSave()
                                dismiss()
                            } catch { message = error.localizedDescription }
                        }
                    }
                }
            }.navigationTitle(
                vehicle == nil ? "Nuevo vehículo" : "Editar vehículo"
            ).toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }.onAppear {
            if let v = vehicle {
                plate = v.plate
                brand = v.brand
                model = v.model
                year = String(v.year ?? 2024)
                category = v.category
                seats = String(v.seats ?? 5)
                hourly = String(v.hourlyRate)
                daily = String(v.dailyRate)
                agencyId = v.agencyId
                description = v.description ?? ""
                status = v.status
            } else {
                agencyId = agencies.first?.id
            }
        }
    }
    
    private func save() async {
        guard let y = Int(year), let s = Int(seats), let h = Double(hourly),
            let d = Double(daily), let agencyId
        else {
            message = "Completa los campos numéricos y selecciona una agencia."
            return
        }
        let p = VehiclePayload(
            plate: plate,
            brand: brand,
            model: model,
            year: y,
            category: category,
            seats: s,
            hourlyRate: h,
            dailyRate: d,
            currentAgencyId: agencyId,
            description: description.isEmpty ? nil : description,
            status: status
        )
        do {
            if let vehicle {
                _ = try await service.updateVehicle(vehicle.id, p)
            } else {
                _ = try await service.createVehicle(p)
            }
            await onSave()
            dismiss()
        } catch { message = error.localizedDescription }
    }
}

struct AdminAgenciesView: View {
    @State private var items: [AgencyDTO] = []
    @State private var showCreate = false
    @State private var error: String?
    private let service = RentCarService.shared
    var body: some View {
        List {
            if let error { Text(error).foregroundStyle(.red) }
            ForEach(items) { item in
                NavigationLink {
                    AdminAgencyEditorView(agency: item) { await load() }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(item.name).font(.headline)
                            Spacer()
                            StatusPill(
                                value: item.active ? "ACTIVE" : "INACTIVE"
                            )
                        }
                        Text("\(item.department) · \(item.province ?? "")")
                            .font(.caption).foregroundStyle(.secondary)
                        Text(item.address ?? "").font(.caption)
                    }
                }
            }
        }.listStyle(.plain).overlay(alignment: .bottomTrailing) {
            Button {
                showCreate = true
            } label: {
                Image(systemName: "plus").font(.title2.bold()).foregroundStyle(
                    .white
                ).frame(width: 54, height: 54).background(
                    AppTheme.accent,
                    in: Circle()
                ).shadow(radius: 5)
            }.padding(20)
        }
        .sheet(isPresented: $showCreate) {
            AdminAgencyEditorView(agency: nil) { await load() }
        }
        .refreshable { await load() }.task { await load() }
    }
    private func load() async {
        do {
            items = try await service.adminAgencies()
            error = nil
        } catch { self.error = error.localizedDescription }
    }
}

struct AdminAgencyEditorView: View {
    let agency: AgencyDTO?
    let onSave: () async -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var department = "Ica"
    @State private var province = ""
    @State private var address = ""
    @State private var phone = ""
    @State private var active = true
    @State private var message: String?
    private let service = RentCarService.shared
    var body: some View {
        NavigationStack {
            Form {
                Section("Agencia") {
                    TextField("Nombre", text: $name)
                    TextField("Departamento", text: $department)
                    TextField("Provincia", text: $province)
                    TextField("Dirección", text: $address)
                    TextField("Teléfono", text: $phone).keyboardType(.phonePad)
                    Toggle("Activa", isOn: $active)
                }
                if let message { Text(message).foregroundStyle(.red) }
                Button("Guardar agencia") { Task { await save() } }
                if let agency {
                    Button("Desactivar agencia", role: .destructive) {
                        Task {
                            do {
                                try await service.deactivateAgency(agency.id)
                                await onSave()
                                dismiss()
                            } catch { message = error.localizedDescription }
                        }
                    }
                }
            }.navigationTitle(
                agency == nil ? "Nueva agencia" : "Editar agencia"
            ).toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }.onAppear {
            if let a = agency {
                name = a.name
                department = a.department
                province = a.province ?? ""
                address = a.address ?? ""
                phone = a.phone ?? ""
                active = a.active
            }
        }
    }
    private func save() async {
        let p = AgencyPayload(
            name: name,
            department: department,
            province: province.isEmpty ? nil : province,
            address: address.isEmpty ? nil : address,
            phone: phone.isEmpty ? nil : phone,
            active: active
        )
        do {
            if let agency {
                _ = try await service.updateAgency(agency.id, p)
            } else {
                _ = try await service.createAgency(p)
            }
            await onSave()
            dismiss()
        } catch { message = error.localizedDescription }
    }
}

struct AdminUsersView: View {
    @State private var items: [UserDTO] = []
    @State private var showCreate = false
    @State private var error: String?
    private let service = RentCarService.shared
    var body: some View {
        List {
            if let error { Text(error).foregroundStyle(.red) }
            ForEach(items) { user in
                NavigationLink {
                    AdminUserEditorView(user: user) { await load() }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(user.fullName).font(.headline)
                            Spacer()
                            Text(
                                user.role == "ROLE_ADMIN" ? "ADMIN" : "USUARIO"
                            ).font(.caption2.bold()).foregroundStyle(
                                AppTheme.primary
                            )
                        }
                        Text(user.email).font(.caption).foregroundStyle(
                            .secondary
                        )
                        Text(
                            "\(user.documentType ?? "") · \(user.documentNumber ?? "")"
                        ).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
        }.listStyle(.plain).overlay(alignment: .bottomTrailing) {
            Button {
                showCreate = true
            } label: {
                Image(systemName: "person.badge.plus").font(.title2.bold())
                    .foregroundStyle(.white).frame(width: 54, height: 54)
                    .background(AppTheme.accent, in: Circle()).shadow(radius: 5)
            }.padding(20)
        }
        .sheet(isPresented: $showCreate) { CreateAdminView { await load() } }
        .refreshable { await load() }.task { await load() }
    }
    private func load() async {
        do {
            items = try await service.adminUsers()
            error = nil
        } catch { self.error = error.localizedDescription }
    }
}

struct AdminUserEditorView: View {
    let user: UserDTO
    let onSave: () async -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var enabled = true
    @State private var message: String?
    private let service = RentCarService.shared
    var body: some View {
        Form {
            Section("Cuenta") {
                LabeledContent("Correo", value: user.email)
                LabeledContent("Rol", value: user.role)
                Toggle("Usuario habilitado", isOn: $enabled)
            }
            Section("Datos") {
                TextField("Nombres", text: $firstName)
                TextField("Apellidos", text: $lastName)
                TextField("Teléfono", text: $phone)
                TextField("Dirección", text: $address)
            }
            if let message { Text(message).foregroundStyle(.red) }
            Button("Guardar cambios") { Task { await save() } }
        }.navigationTitle("Editar usuario")
            .onAppear {
                firstName = user.firstName
                lastName = user.lastName
                phone = user.phone ?? ""
                address = user.address ?? ""
                enabled = user.enabled ?? true
            }
    }
    private func save() async {
        do {
            _ = try await service.updateUser(
                user.id,
                AdminUserPayload(
                    firstName: firstName,
                    lastName: lastName,
                    phone: phone.isEmpty ? nil : phone,
                    address: address.isEmpty ? nil : address,
                    enabled: enabled
                )
            )
            await onSave()
            dismiss()
        } catch { message = error.localizedDescription }
    }
}

struct CreateAdminView: View {
    let onSave: () async -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var documentType = "DNI"
    @State private var documentNumber = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var message: String?
    private let service = RentCarService.shared
    var body: some View {
        NavigationStack {
            Form {
                Section("Datos del administrador") {
                    TextField("Nombres", text: $firstName)
                    TextField("Apellidos", text: $lastName)
                    Picker("Documento", selection: $documentType) {
                        Text("DNI").tag("DNI")
                        Text("CE").tag("CE")
                        Text("RUC").tag("RUC")
                    }
                    TextField("Número de documento", text: $documentNumber)
                    TextField("Teléfono", text: $phone)
                    TextField("Dirección", text: $address)
                }
                Section("Credenciales") {
                    TextField("Correo", text: $email).keyboardType(
                        .emailAddress
                    ).textInputAutocapitalization(.never)
                    SecureField("Contraseña (mín. 12)", text: $password)
                }
                if let message { Text(message).foregroundStyle(.red) }
                Button("Crear administrador") { Task { await save() } }
            }.navigationTitle("Nuevo administrador").toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
    private func save() async {
        let p = CreateAdminPayload(
            email: email,
            password: password,
            documentType: documentType,
            documentNumber: documentNumber,
            firstName: firstName,
            lastName: lastName,
            phone: phone.isEmpty ? nil : phone,
            address: address.isEmpty ? nil : address
        )
        do {
            _ = try await service.createAdmin(p)
            await onSave()
            dismiss()
        } catch { message = error.localizedDescription }
    }
}
