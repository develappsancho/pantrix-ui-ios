import PantrixCharts
import PantrixComponents
import PantrixFoundation
import QuartzCore
import SwiftUI

/// What a screen costs the main thread: as it opens, and in each frame while it is moved.
///
/// It counts the time the processor gives to the main thread, and not the clock's: a machine that is busy with other
/// things does not change it. A frame has 8.3 milliseconds on a screen of 120 hertz, and 16.7 on one of 60.
@MainActor
final class FrameMeter {
    private var link: CADisplayLink?
    private var last = 0.0
    private(set) var frames: [Double] = []

    /// The processor's time of the thread this is called on, in milliseconds.
    static var spent: Double { Double(clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)) / 1_000_000 }

    func start() {
        frames = []
        last = Self.spent
        let link = CADisplayLink(target: self, selector: #selector(frame))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() -> String {
        link?.invalidate()
        // Frames in which nothing moves cost nothing, and are none.
        let moved = frames.filter { $0 > 0.3 }.sorted()
        guard !moved.isEmpty else { return "nothing moved" }
        // The few longest are the test's own: it reads the whole screen before it presses.
        let (middle, high) = (moved[moved.count / 2], moved[moved.count * 95 / 100])
        return "\(moved.count) frames, half of them within \(written(middle)) ms and 95% within \(written(high)) ms"
    }

    @objc private func frame() {
        let now = Self.spent
        frames.append(now - last)
        last = now
    }
}

private func written(_ time: Double) -> String { String(format: "%.1f", time) }

/// Something large, opened by a press and measured from then on.
struct SpeedFrame<Content: View>: View {
    private let content: Content
    @State private var isOpen = false
    @State private var said = "–"
    @State private var meter = FrameMeter()

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            PantrixText(said).accessibilityIdentifier("said")
            HStack {
                PantrixButton("Open", tagKey: "open") { open() }
                PantrixButton("Measure", tagKey: "measure") { meter.start() }
                PantrixButton("Stop", tagKey: "stop") { said = meter.stop() }
            }
            if isOpen { content } else { Spacer() }
        }
        .padding(16)
    }

    private func open() {
        let start = FrameMeter.spent
        isOpen = true
        // The second turn of the run loop comes after what was opened has been laid out and drawn.
        Task {
            try? await Task.sleep(for: .milliseconds(1500))
            said = "opened in \(written(FrameMeter.spent - start)) ms"
        }
    }
}

/// Ten thousand rows of six columns.
struct SpeedTableScene: View {
    @State private var sort: [PantrixDataTableSort] = []
    private static let rows = Array(0..<10_000)
    private static let columns: [PantrixDataTableColumn<Int>] = (0..<6).map { column in
        .text(key: "\(column)", header: "Column \(column)", width: 140, sortable: true) { "\($0 * (column + 3) % 997)" }
    }

    var body: some View {
        SpeedFrame {
            PantrixDataTable(
                rows: Self.rows,
                columns: Self.columns,
                rowKey: { "\($0)" },
                sort: $sort,
                layout: .table,
                tagKey: "speed"
            )
        }
    }
}

/// A hundred thousand rows of a tree.
struct SpeedTreeScene: View {
    @State private var open: Set<String> = Set((0..<1000).map { "\($0)" })
    private static let nodes = (0..<1000).map { folder in
        PantrixTreeNode(
            key: "\(folder)",
            label: "Folder \(folder)",
            children: (0..<100).map { PantrixTreeNode(key: "\(folder)/\($0)", label: "File \($0)") }
        )
    }

    var body: some View {
        SpeedFrame { PantrixLazyTreeView(nodes: Self.nodes, expanded: $open, tagKey: "speed") }
    }
}

/// Ten thousand lines of an editor.
struct SpeedCodeScene: View {
    @State private var code = PantrixCodeEditorState(
        (0..<10_000).map { "    let value\($0) = compute(\($0), scale: 2)  // line \($0)" }.joined(separator: "\n")
    )

    var body: some View {
        SpeedFrame { PantrixCodeEditor(code, tagKey: "speed") }
    }
}

/// A line of a hundred thousand points, looked at closer and moved along.
struct SpeedChartScene: View {
    @State private var state = PantrixChartState()
    private static let points = (0..<100_000).map { Double(($0 * 7919) % 1013) + 200 * sin(Double($0) / 900) }

    var body: some View {
        SpeedFrame {
            PantrixLineChart(
                data: Array(Self.points.enumerated()),
                x: { $0.offset },
                values: [PantrixChartValue("load", "Load") { $0.element }],
                zoom: PantrixChartZoom(),
                state: state,
                tagKey: "speed"
            )
            .frame(height: 360)
            PantrixButton("The middle", tagKey: "middle") { state.zoom(to: 0.4...0.6) }
        }
    }
}

/// Rows of a list with a picture, two lines and a tag each.
struct SpeedListScene: View {
    var body: some View {
        SpeedFrame {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(0..<5000) { row in
                        PantrixListItem(
                            "Row \(row)",
                            supportingText: "What it says on its second line",
                            tagKey: "row_\(row)",
                            action: {},
                            leading: { PantrixAvatar(accessibilityLabel: nil, initials: "R") },
                            trailing: { PantrixTag("New", tone: .success) }
                        )
                    }
                }
            }
            .accessibilityIdentifier("list")
        }
    }
}
