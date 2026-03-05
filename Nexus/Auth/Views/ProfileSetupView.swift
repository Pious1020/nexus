import SwiftUI

struct ProfileSetupView: View {
    @State var viewModel: ProfileSetupViewModel

    var body: some View {
        ZStack {
            MeshBackgroundView()

            VStack(spacing: 16) {
                VStack(spacing: 6) {
                    Text("Profile")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Set up your campus card")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }

                VStack(spacing: 10) {
                    TextField("Name", text: $viewModel.name)
                        .nexusLiquidField()
                    TextField("Grade", text: $viewModel.grade)
                        .nexusLiquidField()
                    TextField("School", text: $viewModel.school)
                        .nexusLiquidField()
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
                        if viewModel.isSaving {
                            ProgressView().tint(Theme.textPrimary)
                        }
                        Text("Continue")
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                    }
                    .nexusPrimaryCTA(enabled: !viewModel.isSaving)
                }
                .disabled(viewModel.isSaving)
            }
            .padding(18)
            .nexusGlassCard(cornerRadius: 28, padding: 20)
            .padding(18)
            .frame(maxWidth: 560)
        }
        .fontDesign(.rounded)
    }
}
