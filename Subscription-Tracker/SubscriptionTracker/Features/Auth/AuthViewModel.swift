import Foundation
import Observation

/// ViewModel coordinating Face ID authentication and local username/password fallback.
@MainActor
@Observable
final class AuthViewModel {
    private(set) var authState: AuthState = .locked
    private(set) var capability: BiometricCapability
    var username: String = ""
    var password: String = ""
    var errorMessage: String?
    var showLocalLogin: Bool = false

    private let authService: any AuthServicing
    private var hasAttemptedInitialBiometric = false

    init(authService: any AuthServicing = BiometricAuthService()) {
        self.authService = authService
        let detected = authService.biometricCapability()
        self.capability = detected
        self.showLocalLogin = !detected.isAvailable
    }

    /// Triggers Face ID automatically on first launch if supported; otherwise shows local login.
    func handleLaunchIfNeeded() async {
        guard !hasAttemptedInitialBiometric else { return }
        hasAttemptedInitialBiometric = true

        capability = authService.biometricCapability()
        if capability.isAvailable {
            await attemptBiometricUnlock()
        } else {
            showLocalLogin = true
        }
    }

    /// Evaluates biometric authentication via `LocalAuthentication`.
    func attemptBiometricUnlock() async {
        errorMessage = nil
        authState = .authenticating

        let result = await authService.authenticateWithBiometrics(
            reason: "Unlock SubTrack to view your recurring subscriptions."
        )

        switch result {
        case .success:
            authState = .unlocked
        case .failure(let error):
            authState = .locked
            showLocalLogin = true
            errorMessage = error.localizedDescription
        }
    }

    /// Validates local username and password when biometrics are unavailable or bypassed.
    func signInWithLocalCredentials() {
        errorMessage = nil
        let result = authService.validateLocalCredentials(username: username, password: password)

        switch result {
        case .success:
            password = ""
            authState = .unlocked
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    /// Re-locks the application and clears sensitive input fields.
    func lockApp() {
        password = ""
        errorMessage = nil
        hasAttemptedInitialBiometric = false
        authState = .locked
    }
}
