import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var user: UserDTO?
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var loading = false
    @State private var message: String?
    private let service = RentCarService.shared
    var body: some View {
        NavigationStack {
            Form {
                Section("Cuenta") {
                    LabeledContent("Correo", value: user?.email ?? "—")
                    LabeledContent(
                        "Documento",
                        value:
                            "\(user?.documentType ?? "—") · \(user?.documentNumber ?? "—")"
                    )
                    LabeledContent(
                        "Rol",
                        value: user?.role == "ROLE_ADMIN"
                            ? "Administrador" : "Usuario"
                    )
                }
                Section("Información personal") {
                    TextField("Nombres", text: $firstName)
                    TextField("Apellidos", text: $lastName)
                    TextField("Teléfono", text: $phone).keyboardType(.phonePad)
                    TextField("Dirección", text: $address)
                    Button {
                        Task { await save() }
                    } label: {
                        if loading {
                            ProgressView()
                        } else {
                            Text("Guardar cambios")
                        }
                    }.disabled(loading)
                }
                if let message { Text(message).font(.footnote) }
                Section {
                    Button("Cerrar sesión", role: .destructive) {
                        session.logout()
                    }
                }
                Section("Conexión") { APISettingsView() }
            }
            .navigationTitle("Mi cuenta")
            .task { await load() }
        }
    }
    
    private func load() async {
        do {
            let u = try await service.profile()
            user = u
            firstName = u.firstName
            lastName = u.lastName
            phone = u.phone ?? ""
            address = u.address ?? ""
        } catch { message = error.localizedDescription }
    }
    
    private func save() async {
        loading = true
        defer { loading = false }
        do {
            user = try await service.updateProfile(
                UpdateProfilePayload(
                    firstName: firstName,
                    lastName: lastName,
                    phone: phone.isEmpty ? nil : phone,
                    address: address.isEmpty ? nil : address
                )
            )
            message = "Perfil actualizado."
        } catch { message = error.localizedDescription }
    }
}

struct APISettingsView: View {
    @State private var url =
        UserDefaults.standard.string(forKey: "apiBaseURL")
        ?? "http://localhost:8080"
    @State private var saved = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("URL base del backend").font(.caption).foregroundStyle(
                .secondary
            )
            TextField("http://192.168.1.10:8080", text: $url)
                .textInputAutocapitalization(.never).keyboardType(.URL)
                .autocorrectionDisabled()
            Button("Guardar URL") {
                UserDefaults.standard.set(
                    url.trimmingCharacters(in: CharacterSet(charactersIn: "/")),
                    forKey: "apiBaseURL"
                )
                saved = true
            }
            if saved {
                Text(
                    "URL guardada. Reinicia la consulta si cambiaste de servidor."
                ).font(.caption).foregroundStyle(AppTheme.success)
            }
            Text(
                "Simulador: localhost. iPhone físico: usa la IP local de tu Mac o la dirección del servidor."
            ).font(.caption).foregroundStyle(.secondary)
        }
    }
}
