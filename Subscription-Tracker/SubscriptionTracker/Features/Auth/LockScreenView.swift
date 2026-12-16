import SwiftUI

/// Launch authentication gate supporting Face ID with automatic local credential fallback.
struct LockScreenView: View {
    @Bindable var viewModel: AuthViewModel

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.accentColor.opacity(0.16),
                    Color(.systemGroupedBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    Spacer(minLength: 36)

                    // App Brand Header
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.accentColor, Color.accentColor.opacity(0.75)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 84, height: 84)
                                .shadow(color: Color.accentColor.opacity(0.32), radius: 14, x: 0, y: 8)

                            Image(systemName: viewModel.capability.isAvailable ? "faceid" : "creditcard.and.123")
                                .font(.system(size: 38, weight: .semibold))
                                .foregroundStyle(.white)
                        }

                        Text("SubTrack")
                            .font(.largeTitle.bold())

                        Text("Your recurring payments, organized.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if viewModel.showLocalLogin {
                        LocalLoginCardView(viewModel: viewModel)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    } else {
                        VStack(spacing: 16) {
                            if viewModel.authState == .authenticating {
                                ProgressView("Authenticating with \(viewModel.capability.displayName)…")
                                    .controlSize(.regular)
                            } else {
                                Button {
                                    Task { await viewModel.attemptBiometricUnlock() }
                                } label: {
                                    Label("Unlock with \(viewModel.capability.displayName)", systemImage: "faceid")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                }
                                .buttonStyle(.borderedProminent)
                            }

                            Button("Use Username & Password") {
                                withAnimation(.snappy) {
                                    viewModel.showLocalLogin = true
                                }
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        }
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .task {
            await viewModel.handleLaunchIfNeeded()
        }
    }
}
