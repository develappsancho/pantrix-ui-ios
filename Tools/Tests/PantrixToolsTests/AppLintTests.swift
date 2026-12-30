import Foundation
import Testing

@testable import PantrixTools

struct AppLintTests {
    /// What the rules find in an app's source.
    private func found(_ source: String, _ lint: AppLint = AppLint()) -> [AppLint.AppFinding] {
        lint.findings(in: source, path: "App/Page.swift")
    }

    private func rules(_ source: String, _ lint: AppLint = AppLint()) -> [String] {
        found(source, lint).map(\.finding.rule)
    }

    // MARK: Controls

    @Test(arguments: [
        #"PantrixButton(save) { store() }"#,
        #"PantrixButton(save, tagKey: nil) { store() }"#,
        #"PantrixTextArea(text: $note)"#,
        #"PantrixSelect<Country>(options: countries, selected: $country)"#,
        #"page.pantrixCommandPalette(visible: $isOpen, commands: commands) { run($0) }"#,
        #"PantrixButton(accessibilityLabel: save, action: store) { Icon().accessibilityIdentifier("x") }"#
    ])
    func `a control without a key is found`(_ source: String) {
        #expect(rules(source) == ["UntaggedControl"])
    }

    @Test(arguments: [
        #"PantrixButton(save, tagKey: "save") { store() }"#,
        #"PantrixTextField(field: form.email)"#,
        #"PantrixButton(save) { store() }.padding().accessibilityIdentifier("save")"#,
        #"PantrixButton(save) { store() }.pantrixTestTag("Button_save")"#,
        #"PantrixText(title)"#,
        #"store.PantrixButton(save)"#,
        #"#Preview { PantrixButton(save) { store() } }"#
    ])
    func `a control that is found by a name, and what is no control, is left alone`(_ source: String) {
        #expect(rules(source).isEmpty)
    }

    @Test(arguments: [
        (#"PantrixListItem(name) { open() }"#, true),
        (#"PantrixListItem(name, action: open)"#, true),
        (#"PantrixListItem(name, action: nil)"#, false),
        (#"PantrixListItem(name, leading: { Icon() })"#, false),
        (#"PantrixListItem(name, checked: $isOn)"#, true),
        (#"PantrixListItem(name, checked: $isOn, tagKey: "wifi")"#, false),
        (#"PantrixChip(word)"#, false),
        (#"PantrixChip(word, onRemove: remove)"#, true),
        (#"PantrixChip(word, selected: $isOn)"#, true),
        (#"PantrixCard { Words() }"#, false),
        (#"PantrixCard { open() } content: { Words() }"#, true),
        (#"PantrixCard(action: open) { Words() }"#, true),
        (#"PantrixBarChart(data: rows, x: { $0.name }, values: values)"#, false),
        (#"PantrixBarChart(data: rows, x: { $0.name }, values: values) { open($0) }"#, true),
        (#"PantrixPieChart(slices: slices, onSelect: open)"#, true),
        (#"PantrixPieChart(slices: slices, center: { Words() })"#, false),
        (#"PantrixPieChart(slices: slices, tagKey: "share") { open($0) }"#, false)
    ])
    func `what is pressed only with an action is a control only with one`(_ source: String, _ isControl: Bool) {
        #expect(rules(source).isEmpty == !isControl)
    }

    @Test func `controls of the app's own are held to it when they are named`() {
        let source = "AppButton(save) { store() }"
        #expect(rules(source).isEmpty)
        #expect(rules(source, AppLint(controls: ["AppButton"])) == ["UntaggedControl"])
    }

    /// The components that take a `tagKey` and are read, or are only the ground their own parts stand on: each of those
    /// has a key of its own.
    private static let read: Set = [
        "PantrixAlert", "PantrixAutoText", "PantrixAvatar", "PantrixBadge", "PantrixButtonGroup",
        "PantrixCardSkeleton", "PantrixCodeBlock", "PantrixDiagnosticsInspector", "PantrixDiffView",
        "PantrixEmptyState", "PantrixFileItem", "PantrixGauge", "PantrixGraphZoom", "PantrixIcon", "PantrixImage",
        "PantrixJsonView", "PantrixKeycaps", "PantrixLazyPageScaffold", "PantrixListDetailScaffold", "PantrixMenu",
        "PantrixMeterGroup", "PantrixPageScaffold", "PantrixPopover", "PantrixProgressCircle",
        "PantrixShowcaseScaffold", "PantrixSkeleton", "PantrixSkeletonText", "PantrixSparkline", "PantrixSpinner",
        "PantrixSupportingPaneScaffold", "PantrixTabletopLayout", "PantrixText", "PantrixTooltip", "PantrixTopBar",
        "PantrixTwoPane", "pantrixDialog", "pantrixModal", "pantrixSheet"
    ]

    @Test func `every component that takes a key is known`() throws {
        let repository = try #require(Repository.around(URL(filePath: #filePath)))
        let lines = try ["PantrixComponents", "PantrixCharts"].flatMap { module in
            try String(contentsOf: repository.root.appending(path: "API/\(module).txt"), encoding: .utf8)
                .split(separator: "\n")
        }
        // A view is made on the main actor; what a component is told of, such as a tab, is a value.
        let taking = lines.filter { $0.contains("tagKey:") && $0.contains("| @MainActor") }.compactMap { line in
            line.firstMatch(of: /^(?:View\.)?(\w+?)(?:\.init)?\(/).map { String($0.1) }
        }
        let known = UntaggedControl.controls.union(UntaggedControl.pressed.keys).union(Self.read)
        #expect(Set(taking).subtracting(known).sorted() == [], "add it to `UntaggedControl`, or to those that are read")
        #expect(known.subtracting(taking).sorted() == [], "the library has no such component")
        #expect(UntaggedControl.controls.isDisjoint(with: UntaggedControl.pressed.keys))
    }

    // MARK: Pictures

    @Test(arguments: [
        (#"PantrixImage(photo)"#, true),
        (#"PantrixImage(photo, accessibilityLabel: "")"#, true),
        (#"PantrixIcon(.star, accessibilityLabel: " ")"#, true),
        (#"PantrixImage(photo, accessibilityLabel: nil)"#, false),
        (#"PantrixImage(photo, accessibilityLabel: name)"#, false),
        (#"PantrixImage(photo).accessibilityHidden(true)"#, false),
        (#"PantrixIcon(.star)"#, false)
    ])
    func `a picture says what it shows, or that it is decoration`(_ source: String, _ isFound: Bool) {
        #expect(rules(source) == (isFound ? ["ImageWithoutDescription"] : []))
    }

    // MARK: Sides

    @Test(arguments: [
        ("label.textAlignment = .left", true),
        ("let side = NSTextAlignment.right", true),
        ("view.leftAnchor.constraint(equalTo: other.rightAnchor)", true),
        (#"Image(systemName: "chevron.left")"#, true),
        (#"Label(back, systemImage: "arrow.left.circle.fill")"#, true),
        ("label.textAlignment = .center", false),
        ("drag.edge = .left", false),
        ("view.leadingAnchor.constraint(equalTo: other.trailingAnchor)", false),
        (#"Image(systemName: "chevron.backward")"#, false),
        (#"Image(systemName: "chevron.left.forwardslash.chevron.right")"#, false),
        (#"Image(systemName: "arrow.left.and.right")"#, false),
        (#"Image(systemName: "sidebar.left")"#, false)
    ])
    func `a side turns with the language`(_ source: String, _ isFound: Bool) {
        #expect(Set(rules(source)) == (isFound ? ["FixedSide"] : []))
    }

    @Test func `a symbol that turns is named`() {
        let message = found(#"Image(systemName: "arrow.left.circle.fill")"#).first?.finding.message
        #expect(message?.hasSuffix("`arrow.backward.circle.fill`") == true)
    }

    // MARK: The command

    @Test func `a finding is written as Xcode reads it, and weighs what it is told to`() {
        let source = "let a = 1\nlet b = PantrixButton(save) { store() }"
        #expect(found(source).first?.description.hasPrefix("App/Page.swift:2:9: warning: `PantrixButton`") == true)
        #expect(found(source, AppLint(isStrict: true)).map(\.weight) == [.error])
        #expect(found("label.textAlignment = .left").map(\.weight) == [.error])
        #expect(found(source, AppLint(without: ["UntaggedControl"])).isEmpty)
    }

    @Test func `a finding is let off with its reason`() {
        #expect(rules("label.textAlignment = .left  // lint:allow FixedSide: Code is written from the left.").isEmpty)
        #expect(rules("label.textAlignment = .left  // lint:allow FixedSide:") == ["Allowance"])
        #expect(rules("let a = 1  // lint:allow FixedSide: Nothing is here.") == ["Allowance"])
        // Other tools have allowances of their own.
        #expect(rules("let a = 1  // lint:allow LineLength: A long word.").isEmpty)
    }

    @Test func `the folders of an app are read, without its tests and what it only takes in`() throws {
        let files = FileManager.default
        let root = files.temporaryDirectory.appending(path: "app-\(UUID().uuidString)")
        defer { try? files.removeItem(at: root) }
        for path in ["App/Page.swift", "App/Old/Page.swift", "AppTests/Page.swift", "Pods/Page.swift", "App/a.txt"] {
            let file = root.appending(path: path)
            try files.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try "let a = PantrixTextField(text: $name)".write(to: file, atomically: true, encoding: .utf8)
        }
        func read(_ lint: AppLint) throws -> [String] {
            try lint.findings(in: [root.path]).map { String($0.finding.file.dropFirst(root.path.count + 1)) }
        }
        #expect(try read(AppLint()) == ["App/Old/Page.swift", "App/Page.swift"])
        #expect(try read(AppLint(excluded: ["*/Old/*"])) == ["App/Page.swift"])
        #expect(try AppLint().findings(in: [root.appending(path: "App/Page.swift").path]).count == 1)
        #expect(throws: (any Error).self) { try AppLint().findings(in: [root.path + "/Nowhere"]) }
    }
}
