import SwiftUI

/// Displays a lightweight category thumbnail from `Assets.xcassets` with consistent framing.
struct ServiceThumbnailView: View {
    let category: SubscriptionCategory
    var size: CGFloat = 44

    var body: some View {
        Image(category.thumbnailAssetName)
            .resizable()
            .interpolation(.high)
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
            .shadow(color: category.tintColor.opacity(0.18), radius: 4, x: 0, y: 2)
            .accessibilityLabel("\(category.rawValue) icon")
    }
}
