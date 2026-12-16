import SwiftUI

/// Categorizes subscriptions for filtering, analytics, and lightweight thumbnail display.
enum SubscriptionCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case entertainment = "Entertainment"
    case music = "Music"
    case education = "Education"
    case cloudStorage = "Cloud Storage"
    case news = "News"
    case productivity = "Productivity"
    case fitness = "Fitness"
    case other = "Other"

    var id: String { rawValue }

    /// Asset catalog thumbnail name for lightweight visual cards.
    var thumbnailAssetName: String {
        switch self {
        case .entertainment: return "ThumbEntertainment"
        case .music: return "ThumbMusic"
        case .education: return "ThumbEducation"
        case .cloudStorage: return "ThumbCloud"
        case .news: return "ThumbNews"
        case .productivity: return "ThumbProductivity"
        case .fitness: return "ThumbFitness"
        case .other: return "ThumbOther"
        }
    }

    /// SF Symbol fallback for compact chips and headers.
    var systemIconName: String {
        switch self {
        case .entertainment: return "tv.fill"
        case .music: return "music.note"
        case .education: return "graduationcap.fill"
        case .cloudStorage: return "icloud.fill"
        case .news: return "newspaper.fill"
        case .productivity: return "sparkles.rectangle.stack.fill"
        case .fitness: return "figure.run"
        case .other: return "square.grid.2x2.fill"
        }
    }

    /// Semantic tint color aligned with Apple HIG.
    var tintColor: Color {
        switch self {
        case .entertainment: return Color(red: 0.90, green: 0.24, blue: 0.36)
        case .music: return Color(red: 0.92, green: 0.20, blue: 0.52)
        case .education: return Color(red: 0.16, green: 0.52, blue: 0.92)
        case .cloudStorage: return Color(red: 0.14, green: 0.64, blue: 0.84)
        case .news: return Color(red: 0.94, green: 0.46, blue: 0.16)
        case .productivity: return Color(red: 0.32, green: 0.36, blue: 0.90)
        case .fitness: return Color(red: 0.16, green: 0.70, blue: 0.38)
        case .other: return Color(red: 0.46, green: 0.50, blue: 0.58)
        }
    }
}
