import SwiftUI

/// Shared visual language for the "cozy naming workshop" concept (SPEC §13).
/// TODO(ui-screens): flesh out the full palette/type ramp; these are starting
/// values so feature packages have something real to build against.
public enum DesignTokens {
    public enum Palette {
        public static let cream = Color(red: 0.98, green: 0.95, blue: 0.89)
        public static let lightWood = Color(red: 0.87, green: 0.76, blue: 0.61)
        public static let mango = Color(red: 1.0, green: 0.6, blue: 0.2)
        public static let poolBlue = Color(red: 0.4, green: 0.75, blue: 0.85)
        public static let mintGreen = Color(red: 0.55, green: 0.85, blue: 0.65)
    }

    public enum CornerRadius {
        public static let small: CGFloat = 20
        public static let large: CGFloat = 28
    }

    public enum Typography {
        /// SF Rounded, per SPEC §13. Generated name uses `.bold` at a generous size.
        public static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
    }
}
