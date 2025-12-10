//
//  Login.swift
//  FinanzasApp
//
//  Created by Liz on 07/12/25.
//


import SwiftUI

struct Login: View {
    @StateObject private var viewModel = Auth()
    @State private var alert = false

    @State private var isRegister = false
    @State private var name: String = ""
    @State private var confirmPassword: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.12),
                        Color(.systemBackground)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 4) {
                            Text("App de Finanzas")
                                .font(.system(.largeTitle, design: .rounded).bold())
                                .multilineTextAlignment(.center)

                            Text(isRegister
                                 ? "Crea una cuenta para comenzar a registrar tus finanzas"
                                 : "Inicia sesión para ver tu resumen financiero")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 40)

                        HStack(spacing: 0) {
                            tabButton(
                                title: "Iniciar sesión",
                                isActive: !isRegister
                            ) {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    isRegister = false
                                }
                            }

                            tabButton(
                                title: "Registrarse",
                                isActive: isRegister
                            ) {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    isRegister = true
                                }
                            }
                        }
                        .padding(.horizontal, 32)

                        VStack(spacing: 18) {

                            if isRegister {
                                inputField(
                                    label: "Nombre",
                                    systemImage: "person",
                                    content: {
                                        TextField("Tu nombre", text: $name)
                                            .textInputAutocapitalization(.words)
                                            .autocorrectionDisabled()
                                    }
                                )
                            }

                            inputField(
                                label: "Correo",
                                systemImage: "envelope",
                                content: {
                                    TextField("nombre@gmail.com", text: $viewModel.email)
                                        .textInputAutocapitalization(.never)
                                        .keyboardType(.emailAddress)
                                        .autocorrectionDisabled()
                                }
                            )

                            inputField(
                                label: "Contraseña",
                                systemImage: "lock",
                                content: {
                                    SecureField("********", text: $viewModel.password)
                                }
                            )

                            if isRegister {
                                inputField(
                                    label: "Confirmar contraseña",
                                    systemImage: "lock.rotation",
                                    content: {
                                        SecureField("********", text: $confirmPassword)
                                    }
                                )

                                if !confirmPassword.isEmpty && confirmPassword != viewModel.password {
                                    Text("Las contraseñas no coinciden")
                                        .font(.caption2)
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .padding(20)
                        .background(.thinMaterial)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 8)
                        .padding(.horizontal)

                        Button {
                            Task {
                                if isRegister {
                                    await viewModel.register(name: name)
                                } else {
                                    await viewModel.login()
                                }

                                if viewModel.errorMessage != nil {
                                    alert = true
                                }
                            }
                        } label: {
                            Group {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                } else {
                                    Text(isRegister ? "Crear cuenta" : "Iniciar sesión")
                                        .font(.headline)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(submit ? Color.blue : Color.gray.opacity(0.4))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .disabled(!submit)
                        .padding(.horizontal)

                        Spacer(minLength: 24)
                    }
                }
            }
            .alert("Error", isPresented: $alert) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Error desconocido")
            }
            .navigationDestination(isPresented: $viewModel.isAuthenticated) {
                DashboardView(auth: viewModel)
            }
        }
    }

    private func tabButton(
        title: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isActive ? .semibold : .regular))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isActive ? Color.white : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .foregroundColor(isActive ? .blue : .secondary)
        .background(
            Capsule()
                .fill(Color.blue.opacity(0.12))
        )
        .clipShape(Capsule())
    }

    private func inputField<Content: View>(
        label: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .foregroundColor(.blue)
                    .frame(width: 20)

                content()
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(10)
        }
    }
    
    private var submit: Bool {
        if viewModel.isLoading { return false }

        if isRegister {
            return !name.isEmpty &&
                   !viewModel.email.isEmpty &&
                   !viewModel.password.isEmpty &&
                   !confirmPassword.isEmpty &&
                   viewModel.password == confirmPassword
        } else {
            return !viewModel.email.isEmpty &&
                   !viewModel.password.isEmpty
        }
    }
}

#Preview {
    Login()
}
