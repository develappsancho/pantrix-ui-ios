import Accessibility
import SwiftUI

/// Has a screen reader say something that came up by itself.
///
/// - Parameters:
///   - words: What is said.
///   - isUrgent: Whether it interrupts what the screen reader is saying: something failed.
///   - waits: Whether it waits for what is being said to end: for what nobody asked for. What answers a key does not,
///     or a key held down would leave a queue behind.
package func announce(_ words: String, isUrgent: Bool, waits: Bool = false) {
    var words = AttributedString(words)
    words.accessibilitySpeechAnnouncementPriority = isUrgent ? .high : waits ? .low : .default
    AccessibilityNotification.Announcement(words).post()
}

extension View {
    /// Stands a mark on the first line of the text beside it, in a stack that lines up on the first baseline.
    ///
    /// - Parameter baseline: How far under the middle of the text's line its letters stand.
    package func onTheFirstLine(_ baseline: CGFloat) -> some View {
        alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + baseline }
    }
}
