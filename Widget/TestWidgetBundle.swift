import ActivityKit
import SwiftUI
import WidgetKit

@main
struct TestWidgetBundle: WidgetBundle {
    var body: some Widget {
        TestLiveActivityWidget()
    }
}

struct TestLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TestActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: context.state.icon)
                    .font(.title2)
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.state.title).font(.headline)
                    Text(context.state.subtitle).font(.caption).foregroundStyle(.secondary)
                    ProgressView(value: context.state.progress)
                }
                Text("\(Int(context.state.progress * 100))%")
                    .font(.headline.monospacedDigit())
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.85))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: context.state.icon)
                        .font(.title2)
                        .foregroundStyle(.orange)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(Int(context.state.progress * 100))%")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.orange)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.title).font(.headline)
                        Text(context.state.subtitle).font(.caption).foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: context.state.progress)
                        .tint(.orange)
                }
            } compactLeading: {
                Image(systemName: context.state.icon).foregroundStyle(.orange)
            } compactTrailing: {
                Text("\(Int(context.state.progress * 100))%")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.orange)
            } minimal: {
                Image(systemName: context.state.icon).foregroundStyle(.orange)
            }
            .keylineTint(.orange)
        }
    }
}
