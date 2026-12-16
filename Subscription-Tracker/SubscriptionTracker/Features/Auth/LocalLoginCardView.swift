import SwiftUI

/// Clean, Apple-styled local sign-in card used when Face ID is unavailable or declined.
struct LocalLoginCardView: View {
    @Bindable var viewModel: AuthViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case username
        case password
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sign In")
                    .font(.title3.weight(.semibold))
                Text("Enter your local account credentials to continue.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                    TextField("Username or Email", text: $viewModel.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.emailAddress)
                        .submitLabel(.next)
                        .focused($focusedField, equals: .username)
                        .onSubmit { focusedField = .password }
                }
                .padding(12)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                HStack(spacing: 10) {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                    SecureField("Password", text: $viewModel.password)
                        .submitLabel(.go)
                        .focused($focusedField, equals: .password)
                        .onSubmit { viewModel.signInWithLocalCredentials() }
                }
                .padding(12)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            if let errorMessage = viewModel.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                focusedField = nil
                viewModel.signInWithLocalCredentials()
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.accentColor)

            if viewModel.capability.isAvailable {
                Button {
                    Task { await viewModel.attemptBiometricUnlock() }
                } label: {
                    Label("Try \(viewModel.capability.displayName) Again", systemImage: "faceid")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderless)
                .padding(.top, 2)
            }

            // Helpful hint for local testing / simulator environments
            VStack(alignment: .leading, spacing: 2) {
                Text("Demo Credentials")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("User: \(BiometricAuthService.defaultUsername)  •  Pass: \(BiometricAuthService.defaultPassword)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}
