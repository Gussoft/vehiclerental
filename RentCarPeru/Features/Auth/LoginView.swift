import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var isLoading = false
    @State private var error: String?
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Spacer(minLength: 35)
                        HStack(spacing: 12) {
                            Image(systemName: "car.side.fill").font(
                                .system(size: 30, weight: .bold)
                            ).foregroundStyle(.white)
                                .frame(width: 58, height: 58).background(
                                    AppTheme.primary,
                                    in: RoundedRectangle(cornerRadius: 17)
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text("RentCar Perú").font(
                                    .system(size: 28, weight: .bold)
                                ).foregroundStyle(AppTheme.primary)
                                Text("Tu próximo viaje comienza aquí").font(
                                    .subheadline
                                ).foregroundStyle(AppTheme.secondaryText)
                            }
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bienvenido").font(
                                .system(size: 27, weight: .bold)
                            )
                            Text(
                                "Ingresa a tu cuenta para reservar tu vehículo."
                            ).foregroundStyle(AppTheme.secondaryText)
                        }
                        VStack(spacing: 14) {
                            LabeledInput(
                                title: "Correo electrónico",
                                placeholder: "correo@ejemplo.com",
                                text: $email,
                                keyboard: .emailAddress
                            )
                            VStack(alignment: .leading, spacing: 7) {
                                Text("Contraseña").font(
                                    .subheadline.weight(.semibold)
                                )
                                SecureField("Tu contraseña", text: $password)
                                    .textContentType(.password).padding(15)
                                    .background(
                                        .white,
                                        in: RoundedRectangle(cornerRadius: 13)
                                    )
                            }
                        }
                        if let error {
                            Text(error).font(.footnote).foregroundStyle(.red)
                        }
                        Button {
                            Task { await signIn() }
                        } label: {
                            HStack {
                                if isLoading { ProgressView().tint(.white) }
                                Text("Iniciar sesión")
                            }
                        }.buttonStyle(PrimaryButtonStyle()).disabled(
                            isLoading || email.isEmpty || password.isEmpty
                        )
                        HStack {
                            Text("¿Aún no tienes cuenta?").foregroundStyle(
                                AppTheme.secondaryText
                            )
                            Button("Regístrate") { showRegister = true }
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        Spacer(minLength: 24)
                    }.padding(24)
                }
            }
            .sheet(isPresented: $showRegister) { RegisterView() }
        }
    }
    
    private func signIn() async {
        isLoading = true
        error = nil
        do {
            try await session.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        } catch { self.error = error.localizedDescription }
        isLoading = false
    }
}

struct LabeledInput: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.subheadline.weight(.semibold))
            TextField(placeholder, text: $text).keyboardType(keyboard)
                .textInputAutocapitalization(
                    keyboard == .emailAddress ? .never : .words
                )
                .autocorrectionDisabled(keyboard == .emailAddress).padding(15)
                .background(.white, in: RoundedRectangle(cornerRadius: 13))
        }
    }
}

struct RegisterView: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var documentType = "DNI"
    @State private var documentNumber = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var error: String?
    @State private var loading = false
    var body: some View {
        NavigationStack {
            Form {
                Section("Datos personales") {
                    TextField("Nombres", text: $firstName)
                    TextField("Apellidos", text: $lastName)
                    Picker("Tipo de documento", selection: $documentType) {
                        Text("DNI").tag("DNI")
                        Text("CE").tag("CE")
                        Text("RUC").tag("RUC")
                    }
                    TextField("Número de documento", text: $documentNumber)
                        .keyboardType(.numberPad)
                    TextField("Teléfono", text: $phone).keyboardType(.phonePad)
                    TextField("Dirección", text: $address)
                }
                Section("Acceso") {
                    TextField("Correo electrónico", text: $email).keyboardType(
                        .emailAddress
                    ).textInputAutocapitalization(.never)
                    SecureField(
                        "Contraseña (mín. 8 caracteres)",
                        text: $password
                    )
                }
                if let error { Text(error).foregroundStyle(.red) }
                Button {
                    Task { await submit() }
                } label: {
                    if loading { ProgressView() } else { Text("Crear cuenta") }
                }.disabled(loading)
            }
            .navigationTitle("Crear cuenta").navigationBarTitleDisplayMode(
                .inline
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
    
    private func submit() async {
        loading = true
        error = nil
        let payload = RegisterPayload(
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
            try await session.register(payload)
            dismiss()
        } catch { self.error = error.localizedDescription }
        loading = false
    }
}
