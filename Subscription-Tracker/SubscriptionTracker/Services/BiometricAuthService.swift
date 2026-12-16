import Foundation
import LocalAuthentication

/// Abstraction over biometric and local credential authentication for testability.
protocol AuthServicing: Sendable {
    func biometricCapability() -> BiometricCapability
    func authenticateWithBiometrics(reason: String) async -> Result<Void, AuthError>
    func validateLocalCredentials(username: String, password: String) -> Result<Void, AuthError>
}

/// Errors surfaced during biometric or local credential sign-in.
enum AuthError: LocalizedError, Equatable, Sendable {
    case biometricsUnavailable(String)
    case biometricsFailed(String)
    case emptyCredentials
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .biometricsUnavailable(let reason):
            return reason
        case .biometricsFailed(let message):
            return message
        case .emptyCredentials:
            return "Please enter both your username and password."
        case .invalidCredentials:
            return "Invalid username or password. Please try again."
        }
    }
}

/// Concrete authentication service using Apple's `LocalAuthentication` framework
/// with a local username/password fallback when Face ID is unavailable.
struct BiometricAuthService: AuthServicing {
    /// Demo local credentials for environments where Face ID is unsupported or un-enrolled.
    static let defaultUsername = "alex@apple.com"
    static let defaultPassword = "Password123!"

    func biometricCapability() -> BiometricCapability {
        let context = LAContext()
        var error: NSError?
        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)

        if canEvaluate {
            switch context.biometryType {
            case .faceID:
                return .faceID
            case .touchID:
                return .touchID
            default:
                return .unavailable(reason: "Biometric authentication is not configured on this device.")
            }
        } else {
            let reason = error?.localizedDescription ?? "Face ID is not available on this device."
            return .unavailable(reason: reason)
        }
    }

    func authenticateWithBiometrics(reason: String) async -> Result<Void, AuthError> {
        let context = LAContext()
        context.localizedCancelTitle = "Use Password"

        var authError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authError) else {
            let message = authError?.localizedDescription ?? "Face ID is unavailable."
            return .failure(.biometricsUnavailable(message))
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            return success ? .success(()) : .failure(.biometricsFailed("Authentication was not completed."))
        } catch {
            return .failure(.biometricsFailed(error.localizedDescription))
        }
    }

    func validateLocalCredentials(username: String, password: String) -> Result<Void, AuthError> {
        let trimmedUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUser.isEmpty, !password.isEmpty else {
            return .failure(.emptyCredentials)
        }

        let isMatch = trimmedUser.caseInsensitiveCompare(Self.defaultUsername) == .orderedSame
            && password == Self.defaultPassword
        return isMatch ? .success(()) : .failure(.invalidCredentials)
    }
}
