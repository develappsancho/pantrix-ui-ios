import SwiftUI
import Testing

@testable import PantrixFoundation

struct InteractionTests {
    @Test func `a control has at least the room a finger needs, and keeps its own where it is larger`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let view = try await HostedView {
            VStack {
                ForEach([20.0, 60.0], id: \.self) { side in
                    Color.clear.frame(width: side, height: side).minTouchTarget(44)
                        .onGeometryChange(for: CGSize.self, of: \.size) { sizes.value["\(Int(side))"] = $0 }
                }
            }
        }
        await view.settle()
        #expect(sizes.value["20"] == CGSize(width: 44, height: 44))
        #expect(sizes.value["60"] == CGSize(width: 60, height: 60))
        #expect(touchReach(size: 20, min: 44, beyond: 12) == 12)
        #expect(touchReach(size: 40, min: 44, beyond: 12) == 2)
        #expect(touchReach(size: 60, min: 44, beyond: 12) == 0)
    }

    @Test func `a tag follows the policy, and what the view holds stays`() async throws {
        let policy = Box(PantrixTestTagPolicy.stable)
        let view = try await HostedView {
            PantrixTheme(testTagPolicy: policy.value) { Counter().pantrixTestTag("Button_go") }
        }
        try await view.activate("Button_go")
        #expect(try view.element(tagged: "Button_go").label == "1")
        policy.value = .off
        await view.settle()
        #expect(throws: HostedView.Missing.self) { try view.element(tagged: "Button_go") }
        #expect(view.elements.contains { $0.label == "1" }, "the count is kept")
        policy.value = .stable
        await view.settle()
        #expect(try view.element(tagged: "Button_go").label == "1")
    }

    @Test func `scopes inside each other are named one after the other`() async throws {
        let seen = Heard<String?>()
        _ = try await HostedView {
            PantrixTestScope("Checkout") { PantrixTestScope("Payment") { Probe { seen.append($0.pantrixTestScope) } } }
        }
        #expect(seen.last == "Checkout.Payment")
    }

    @Test func `what is under a modal knows it, and the modal itself is not`() async throws {
        let isOpen = Box(false)
        let under = Heard<Bool>()
        let inside = Heard<Bool>()
        let view = try await HostedView {
            PantrixTheme {
                ZStack {
                    Probe { under.append($0.isUnderPantrixModal) }
                    if isOpen.value { PantrixModalLayer { Probe { inside.append($0.isUnderPantrixModal) } } }
                }
            }
        }
        #expect(under.last == false)
        isOpen.value = true
        try await view.settle { under.last == true }
        #expect(inside.last == false)
        isOpen.value = false
        try await view.settle { under.last == false }
    }

    @Test func `one that comes up takes away the one before it`() async throws {
        let shown = Box([true, false])
        let view = try await HostedView {
            PantrixTheme {
                VStack {
                    ForEach([0, 1], id: \.self) { index in
                        Color.clear.pantrixTransient(shown.value[index]) { shown.value[index] = false }
                    }
                }
            }
        }
        #expect(shown.value == [true, false])
        shown.value[1] = true
        try await view.settle { shown.value == [false, true] }
    }

    @Test func `a view crossed by the fold is told it in its own place`() async throws {
        let fold = PantrixWindowFold(
            bounds: CGRect(x: 200, y: 0, width: 0, height: 300),
            orientation: .vertical,
            isHalfOpened: true,
            isSeparating: true,
            isOccluding: false,
            clearance: CGRect(x: 190, y: 0, width: 20, height: 300)
        )
        let book = PantrixWindow(size: CGSize(width: 400, height: 300), posture: .init(folds: [fold]))
        let crossed = Heard<[PantrixWindowFold]>()
        let beside = Heard<[PantrixWindowFold]>()
        let view = try await HostedView {
            PantrixTheme {
                PantrixWindowFrame(book) {
                    ZStack(alignment: .topLeading) {
                        PantrixFoldsReader { folds in
                            let _ = crossed.append(folds)
                            Color.clear
                        }
                        .frame(width: 300, height: 100).offset(x: 50, y: 20)
                        PantrixFoldsReader { folds in
                            let _ = beside.append(folds)
                            Color.clear
                        }
                        .frame(width: 150, height: 100)
                    }
                    .frame(width: 400, height: 300, alignment: .topLeading)
                }
                .padding(.leading, 30)
            }
        }
        try await view.settle {
            crossed.last?.first?.bounds.isNear(CGRect(x: 150, y: -20, width: 0, height: 300)) == true
        }
        let clearance = crossed.last?.first?.clearance
        #expect(
            clearance?.isNear(CGRect(x: 140, y: -20, width: 20, height: 300)) == true,
            "\(clearance.debugDescription)"
        )
        #expect(beside.last?.isEmpty == true)
    }

    /// What a stack holds is drawn by a screen of its own, which the frame's space does not reach into.
    @Test func `a page of a stack in a frame is told the fold in its own place`() async throws {
        let fold = PantrixWindowFold(
            bounds: CGRect(x: 200, y: 0, width: 0, height: 300),
            orientation: .vertical,
            isHalfOpened: true,
            isSeparating: true,
            isOccluding: false,
            clearance: CGRect(x: 190, y: 0, width: 20, height: 300)
        )
        let book = PantrixWindow(size: CGSize(width: 400, height: 300), posture: .init(folds: [fold]))
        let told = Heard<[PantrixWindowFold]>()
        let scale = Box<CGFloat>(1)
        let view = try await HostedView {
            PantrixTheme {
                PantrixWindowFrame(book) {
                    NavigationStack {
                        PantrixFoldsReader { folds in
                            let _ = told.append(folds)
                            Color.clear
                        }
                        .frame(width: 300, height: 100)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .toolbar(.hidden, for: .navigationBar)
                    }
                    .ignoresSafeArea()
                    .frame(width: 400, height: 300)
                }
                .scaleEffect(scale.value, anchor: .topLeading)
                .padding(.leading, 30)
                .padding(.top, 200)
            }
        }
        let place = CGRect(x: 200, y: 0, width: 0, height: 300)
        try await view.settle { told.last?.first?.bounds.isNear(place) == true }
        // Drawn smaller, it is a fold of the same page all the same.
        scale.value = 0.5
        await view.settle()
        #expect(told.last?.first?.bounds.isNear(place) == true, "\(told.last.debugDescription)")
    }

    @Test func `the vertical bar is told to what reaches it`() async throws {
        let bar = PantrixWindowVerticalBar(
            bounds: CGRect(x: 300, y: 0, width: 60, height: 600),
            barBounds: CGRect(x: 294, y: 170, width: 60, height: 300)
        )
        let window = PantrixWindow(size: CGSize(width: 360, height: 600), verticalBar: bar)
        let wide = Heard<PantrixWindowVerticalBar?>()
        let narrow = Heard<PantrixWindowVerticalBar?>()
        let view = try await HostedView {
            PantrixTheme {
                PantrixWindowFrame(window) {
                    ZStack(alignment: .topLeading) {
                        PantrixVerticalBarReader { bar in
                            let _ = wide.append(bar)
                            Color.clear
                        }
                        .frame(width: 360, height: 500).offset(y: 40)
                        PantrixVerticalBarReader { bar in
                            let _ = narrow.append(bar)
                            Color.clear
                        }
                        .frame(width: 200, height: 500)
                    }
                    .frame(width: 360, height: 600, alignment: .topLeading)
                }
            }
        }
        try await view.settle { wide.last??.bounds.isNear(CGRect(x: 300, y: -40, width: 60, height: 600)) == true }
        #expect(wide.last??.barBounds.isNear(CGRect(x: 294, y: 130, width: 60, height: 300)) == true)
        #expect(narrow.last == .some(nil))
    }

    @Test func `content keeps to the larger side of a fold that hides what is under it`() async throws {
        let frame = Box(CGRect.zero)
        func book(isOccluding: Bool) -> PantrixWindow {
            let fold = PantrixWindowFold(
                bounds: CGRect(x: 160, y: 0, width: 0, height: 600),
                orientation: .vertical,
                isHalfOpened: true,
                isSeparating: true,
                isOccluding: isOccluding,
                clearance: CGRect(x: 150, y: 0, width: 20, height: 600)
            )
            return PantrixWindow(size: CGSize(width: 400, height: 600), posture: .init(folds: [fold]))
        }
        let window = Box(book(isOccluding: true))
        let view = try await HostedView(size: CGSize(width: 400, height: 874)) {
            PantrixTheme {
                PantrixWindowFrame(window.value) {
                    Color.clear
                        .onGeometryChange(for: CGRect.self) {
                            $0.frame(in: .global)
                        } action: {
                            frame.value = $0
                        }
                        .keepClearOfFolds()
                        .frame(width: 400, height: 600)
                }
            }
        }
        try await view.settle { frame.value.minX == 170 }
        #expect(frame.value.width == 230)
        window.value = book(isOccluding: false)
        try await view.settle { frame.value.width == 400 }
    }

    @Test func `the side kept is the larger one, and of two the same the one a line starts at`() {
        func kept(foldAt x: CGFloat, _ direction: LayoutDirection = .leftToRight) -> KeptClear {
            let fold = PantrixWindowFold(
                bounds: CGRect(x: x, y: 0, width: 0, height: 600),
                orientation: .vertical,
                isHalfOpened: true,
                isSeparating: true,
                isOccluding: true
            )
            return KeptClear(of: [fold], in: CGRect(x: 0, y: 0, width: 400, height: 600), direction: direction)
        }
        #expect(kept(foldAt: 250).right == 150)
        #expect(kept(foldAt: 150).left == 150)
        #expect(kept(foldAt: 200).right == 200)
        #expect(kept(foldAt: 200, .rightToLeft).left == 200)
        #expect(kept(foldAt: 500) == KeptClear(), "a fold beside it")
    }

    @Test func `a number's field gets the keyboard that writes one`() async throws {
        let view = try await HostedView {
            VStack {
                TextField("a", text: .constant("")).numberKeyboard()
                TextField("b", text: .constant("")).numberKeyboard(decimal: true)
                TextField("c", text: .constant("")).numberKeyboard(withReturnKey: true)
            }
        }
        let keyboards = view.fields.map(\.keyboardType)
        #expect(keyboards == [.numberPad, .decimalPad, .numbersAndPunctuation])
    }

    @Test func `the keyboard goes when the screen beside a field is tapped`() async throws {
        let isFocused = Heard<Bool>()
        let root = Heard<PantrixWindowRoot?>()
        let view = try await HostedView {
            PantrixTheme {
                VStack {
                    FocusedField { isFocused.append($0) }
                    Probe { root.append($0.pantrixWindowRoot) }
                }
                .clearFocusOnTap()
            }
        }
        try await view.settle { isFocused.last == true }
        #expect(root.last??.window != nil, "the theme knows the window it stands in")
        root.last??.window?.endEditing(true)
        try await view.settle { isFocused.last == false }
    }

    @Test func `a page is no wider than its window's measures`() async throws {
        let width = Box(CGFloat.zero)
        let view = try await HostedView(size: CGSize(width: 1300, height: 800)) {
            PantrixTheme {
                Color.clear.onGeometryChange(for: CGFloat.self, of: \.size.width) { width.value = $0 }
                    .maxContentWidth()
            }
        }
        try await view.settle { width.value == 1040 }
    }

    @Test func `a reader measures its own room`() async throws {
        let rooms = Heard<PantrixWindow>()
        let view = try await HostedView {
            PantrixTheme {
                PantrixWindowReader { room in
                    let _ = rooms.append(room)
                    Color.clear
                }
                .frame(width: 320, height: 500)
            }
        }
        try await view.settle { rooms.last?.size == CGSize(width: 320, height: 500) }
        #expect(rooms.last?.widthClass == .compact)
        #expect(rooms.last?.isShort == false)
    }
}

/// A field that asks for the focus as it comes up.
private struct FocusedField: View {
    @FocusState private var isFocused: Bool
    let tell: (Bool) -> Void

    var body: some View {
        TextField("field", text: .constant(""))
            .focused($isFocused)
            .onAppear { isFocused = true }
            .onChange(of: isFocused) { tell(isFocused) }
    }
}

/// A button that counts what it is pressed.
private struct Counter: View {
    @State private var count = 0

    var body: some View { Button("\(count)") { count += 1 } }
}
