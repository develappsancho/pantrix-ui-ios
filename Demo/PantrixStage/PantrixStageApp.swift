import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app the UI tests press: one scene for each launch, asked for by its name, `-scene chart`, and in Arabic with
/// `-language ar`.
///
/// A test inside an app can send no finger, no pointer and no key. These tests stand outside of it and can.
@main
struct PantrixStageApp: App {
    @AppStorage("scene") private var scene = ""
    @AppStorage("language") private var language = "en"

    var body: some SwiftUI.Scene {
        WindowGroup {
            PantrixTheme(locale: language == "ar" ? .arabic : .english) {
                if let stage = Stage(rawValue: scene) {
                    stage.view.background(Color(.systemBackground))
                } else {
                    // Started by hand, the stage offers its scenes.
                    List(Stage.allCases, id: \.self) { stage in
                        Button(stage.rawValue) { scene = stage.rawValue }
                    }
                }
            }
        }
    }
}

/// The scenes, by the name a launch asks for.
enum Stage: String, CaseIterable {
    case alert, back, beside, calendar, cells, chart, clock, closer, editor, fields, foot, graph, grip, keys, layerKeys,
        list
    case marks, over, overlays, pages, panes, pointer, rail, rows, select, systemSheet, table, typed
    case speedChart, speedCode, speedList, speedTable, speedTree

    @ViewBuilder @MainActor
    var view: some View {
        switch self {
        case .alert: AlertScene()
        case .back: BackScene()
        case .beside: BesideScene()
        case .calendar: CalendarScene()
        case .cells: CellsScene()
        case .chart: ChartScene()
        case .clock: ClockScene()
        case .closer: CloserScene()
        case .editor: EditorScene()
        case .fields: FieldsScene()
        case .foot: FootScene()
        case .graph: GraphScene()
        case .grip: GripScene()
        case .keys: KeysScene()
        case .layerKeys: LayerKeysScene()
        case .list: ListScene()
        case .over: OverScene()
        case .marks: MarksScene()
        case .overlays: OverlaysScene()
        case .pages: PagesScene()
        case .panes: PanesScene()
        case .pointer: PointerScene()
        case .rail: RailScene()
        case .rows: RowsScene()
        case .select: SelectScene()
        case .systemSheet: SystemSheetScene()
        case .table: TableScene()
        case .typed: TypedScene()
        case .speedChart: SpeedChartScene()
        case .speedCode: SpeedCodeScene()
        case .speedList: SpeedListScene()
        case .speedTable: SpeedTableScene()
        case .speedTree: SpeedTreeScene()
        }
    }
}

/// A scene: what is tried, and under it what it has come to, which the test reads.
struct SceneFrame<Content: View>: View {
    private let said: String
    private let content: Content

    init(_ said: String, @ViewBuilder content: () -> Content) {
        self.said = said
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            PantrixText(said.isEmpty ? "–" : said).accessibilityIdentifier("said")
            content
            Spacer(minLength: 0)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
