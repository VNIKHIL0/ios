import Foundation

/// Authentication state governing whether the user can access subscription data.
enum AuthState: Equatable, Sendable {
    case locked
    case authenticating
    case unlocked
}

/// Describes the biometric capability of the current device.
enum BiometricCapability: Equatable, Sendable {
    case faceID
    case touchID
    case unavailable(reason: String)

    var isAvailable: Bool {
        switch self {
        case .faceID, .touchID: return true
        case .unavailable: return false
        }
    }

    var displayName: String {
        switch self {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .unavailable: return "Biometrics Unavailable"
        }
    }
}
