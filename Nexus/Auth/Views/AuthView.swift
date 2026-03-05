import SwiftUI

struct AuthView: View {
    @State var viewModel: AuthViewModel

    var body: some View {
        ZStack {
            MeshBackgroundView()

            VStack(spacing: 18) {
                header

                VStack(spacing: 14) {
                    Picker("Mode", selection: $viewModel.mode) {
                        ForEach(AuthViewModel.Mode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(4)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Theme.border, lineWidth: 0.8)
                            .allowsHitTesting(false)
                    }

                    VStack(spacing: 10) {
                        TextField("Email", text: $viewModel.email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .nexusLiquidField()

                        SecureField("Password", text: $viewModel.password)
                            .nexusLiquidField()
                    }

                    if let infoMessage = viewModel.infoMessage {
                        Text(infoMessage)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(.red.opacity(0.92))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        Task { await viewModel.submit() }
                    } label: {
                        HStack(spacing: 10) {
                            if viewModel.isLoading {
                                ProgressView().tint(Theme.textPrimary)
                            }
                            Text(viewModel.mode == .signIn ? "Continue" : "Create Account")
                                .font(.system(.headline, design: .rounded).weight(.semibold))
                        }
                        .nexusPrimaryCTA(enabled: !viewModel.isLoading)
                    }
                    .disabled(viewModel.isLoading)

                    Button {
                        withAnimation(Motion.snappy) {
                            viewModel.bypassSignIn()
                        }
                    } label: {
                        Label("Bypass Sign-In", systemImage: "bolt.horizontal.circle")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .nexusSecondaryCTA()
                    }
                    .disabled(viewModel.isLoading)
                }
                .nexusGlassCard(cornerRadius: 26, padding: 18)
            }
            .padding(18)
            .frame(maxWidth: 520)
        }
        .fontDesign(.rounded)
    }

    private var header: some View {
        VStack(spacing: 7) {
            Text("Nexus")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)

            Text("School social graph")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .nexusGlassCard(cornerRadius: 22, padding: 16)
    }
}
