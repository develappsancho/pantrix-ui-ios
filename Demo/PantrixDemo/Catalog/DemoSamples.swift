import SwiftUI

/// The examples of one page, in the file that has their code.
///
/// The page is read from that file: what is said over the `enum` is its summary, with a line of its list for each
/// feature, and what is said over an example's `struct` is the example's description. The code a card shows is that
/// `struct` as it stands here, compiled into the app that shows it. The Turkish of the same texts stands in
/// `tr.lproj/<name of the file>.md`, and that of what the examples say in `tr.lproj/<name of the file>.strings`.
protocol DemoSamples {
    /// The declarations the page's API lists, as they are named in code: `PantrixButton`, `View.pantrixMenu`.
    static var api: [String] { get }
    static var examples: [DemoExample] { get }
}

extension DemoSamples {
    /// The file's name.
    static var file: String { String(describing: Self.self) }
}

/// One example of a page.
struct DemoExample: Identifiable {
    /// The example's key in every language: the name of its `struct`, without the `Sample` at its end.
    let key: String
    /// The name of its `struct`.
    let name: String
    /// The title in English.
    let title: String
    /// Whether the example lays itself out by the window, and is tried in windows of several sizes.
    let isWindowed: Bool
    /// Whether windows that fold are among them.
    let folds: Bool
    private let make: () -> AnyView

    var id: String { key }
    var view: some View { make() }

    init<Content: View>(
        _ title: String,
        windowed: Bool = false,
        folds: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        name = String(describing: Content.self)
        key = name.hasSuffix("Sample") ? String(name.dropLast("Sample".count)) : name
        self.title = title
        isWindowed = windowed || folds
        self.folds = folds
        make = { AnyView(content()) }
    }
}

extension EnvironmentValues {
    /// Tells the example's card what happened, which it shows as the last event.
    @Entry var exampleLog = ExampleLog()
}

/// Where an example says what happened in it: the card's "Last event".
struct ExampleLog {
    private(set) var last: Binding<String?> = .constant(nil)

    func callAsFunction(_ event: String) { last.wrappedValue = event }
}

extension DemoPage {
    /// The page's examples and the names of its API.
    var samples: any DemoSamples.Type {
        switch self {
        case .colors: ColorsSamples.self
        case .typography: TypographySamples.self
        case .spacing: SpacingSamples.self
        case .iconSizes: IconSizesSamples.self
        case .shapes: ShapesSamples.self
        case .elevation: ElevationSamples.self
        case .motion: MotionSamples.self
        case .density: DensitySamples.self
        case .componentStyles: ComponentStylesSamples.self
        case .themeInsideAnother: NestedThemeSamples.self
        case .button: ButtonSamples.self
        case .iconButton: IconButtonSamples.self
        case .buttonGroup: ButtonGroupSamples.self
        case .link: LinkSamples.self
        case .text: TextSamples.self
        case .autoText: AutoTextSamples.self
        case .icon: IconSamples.self
        case .image: ImageSamples.self
        case .avatar: AvatarSamples.self
        case .badge: BadgeSamples.self
        case .keycaps: KeycapsSamples.self
        case .chip: ChipSamples.self
        case .divider: DividerSamples.self
        case .spinner: SpinnerSamples.self
        case .progressCircle: ProgressCircleSamples.self
        case .skeleton: SkeletonSamples.self
        case .textField: TextFieldSamples.self
        case .filledTextField: FilledTextFieldSamples.self
        case .secureTextField: SecureTextFieldSamples.self
        case .filledSecureTextField: FilledSecureTextFieldSamples.self
        case .autoResizeTextField: AutoResizeTextFieldSamples.self
        case .filledAutoResizeTextField: FilledAutoResizeTextFieldSamples.self
        case .textArea: TextAreaSamples.self
        case .filledTextArea: FilledTextAreaSamples.self
        case .checkbox: CheckboxSamples.self
        case .radioButton: RadioSamples.self
        case .switchButton: SwitchSamples.self
        case .segmentButton: SegmentButtonSamples.self
        case .select: SelectSamples.self
        case .multiSelect: MultiSelectSamples.self
        case .fileDrop: FileDropSamples.self
        case .form: FormSamples.self
        case .datePicker: DatePickerSamples.self
        case .dateTextField: DateTextFieldSamples.self
        case .dateFilledTextField: DateFilledTextFieldSamples.self
        case .timePicker: TimePickerSamples.self
        case .timeTextField: TimeTextFieldSamples.self
        case .timeFilledTextField: TimeFilledTextFieldSamples.self
        case .elasticDatePicker: ElasticDatePickerSamples.self
        case .card: CardSamples.self
        case .surface: SurfaceSamples.self
        case .scaffold: ScaffoldSamples.self
        case .pageScaffold: PageScaffoldSamples.self
        case .showcaseScaffold: ShowcaseScaffoldSamples.self
        case .accordion: AccordionSamples.self
        case .tabs: TabSamples.self
        case .topBar: TopBarSamples.self
        case .toolbar: ToolbarSamples.self
        case .statusBar: StatusBarSamples.self
        case .alert: AlertSamples.self
        case .emptyState: EmptyStateSamples.self
        case .breadcrumb: BreadcrumbSamples.self
        case .navigationBar: NavigationBarSamples.self
        case .navigationRail: NavigationRailSamples.self
        case .sidebar: SidebarSamples.self
        case .dialog: DialogSamples.self
        case .modal: ModalSamples.self
        case .sheet: SheetSamples.self
        case .menu: MenuSamples.self
        case .popover: PopoverSamples.self
        case .tooltip: TooltipSamples.self
        case .snackbar: SnackbarSamples.self
        case .commandPalette: CommandPaletteSamples.self
        case .diagnosticsInspector: DiagnosticsInspectorSamples.self
        case .carousel: CarouselSamples.self
        case .codeBlock: CodeBlockSamples.self
        case .codeEditor: CodeEditorSamples.self
        case .dataTable: DataTableSamples.self
        case .diffView: DiffViewSamples.self
        case .graph: GraphSamples.self
        case .jsonView: JsonViewSamples.self
        case .listItem: ListItemSamples.self
        case .pagination: PaginationSamples.self
        case .treeView: TreeViewSamples.self
        case .lazyTreeView: LazyTreeViewSamples.self
        case .tag: TagSamples.self
        case .chart: ChartSamples.self
        case .lineChart: LineChartSamples.self
        case .areaChart: AreaChartSamples.self
        case .rangeChart: RangeChartSamples.self
        case .barChart: BarChartSamples.self
        case .waterfallChart: WaterfallChartSamples.self
        case .candlestickChart: CandlestickChartSamples.self
        case .pieChart: PieChartSamples.self
        case .gauge: GaugeSamples.self
        case .meterGroup: MeterGroupSamples.self
        case .statusTracker: StatusTrackerSamples.self
        case .sparkline: SparklineSamples.self
        case .scatterChart: ScatterChartSamples.self
        case .radarChart: RadarChartSamples.self
        case .polarChart: PolarChartSamples.self
        case .heatmap: HeatmapSamples.self
        case .treemap: TreemapSamples.self
        case .funnelChart: FunnelChartSamples.self
        case .sankeyChart: SankeyChartSamples.self
        case .ganttChart: GanttChartSamples.self
        case .platform: PlatformSamples.self
        case .haptics: HapticsSamples.self
        case .clipboard: ClipboardSamples.self
        case .files: FilesSamples.self
        case .shortcuts: ShortcutsSamples.self
        case .accessibility: AccessibilitySamples.self
        case .language: LanguageSamples.self
        case .analytics: AnalyticsSamples.self
        case .analyticsConnector: AnalyticsConnectorSamples.self
        case .testTags: TestTagsSamples.self
        case .diagnostics: DiagnosticsSamples.self
        case .buildingBlocks: BuildingBlocksSamples.self
        case .adaptiveWindow: AdaptiveWindowSamples.self
        case .adaptiveVisibility: AdaptiveVisibilitySamples.self
        case .adaptiveLogin: AdaptiveLoginSamples.self
        case .adaptiveTable: AdaptiveTableSamples.self
        case .adaptiveTwoPane: AdaptiveTwoPaneSamples.self
        case .adaptiveListDetail: AdaptiveListDetailSamples.self
        case .adaptiveSupportingPane: AdaptiveSupportingPaneSamples.self
        case .adaptiveTabletop: AdaptiveTabletopSamples.self
        case .adaptiveFoldOverlays: AdaptiveFoldOverlaysSamples.self
        }
    }

    var examples: [DemoExample] { samples.examples }
    var api: [String] { samples.api }
}
