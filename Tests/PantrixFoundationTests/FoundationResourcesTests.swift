import Foundation
import Testing

@testable import PantrixFoundation

struct FoundationResourcesTests {
    /// The App Store reads a library's privacy manifest out of its bundle.
    @Test func `the privacy manifest comes with the module`() throws {
        let file = try #require(FoundationResources.bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try #require(
            try PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil) as? [String: Any]
        )
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)
        #expect((manifest["NSPrivacyCollectedDataTypes"] as? [Any])?.isEmpty == true)
    }
}
