import ActivityKit
import Foundation

struct TestActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var subtitle: String
        var icon: String
        var progress: Double
        var template: String
    }
    var name: String
}
