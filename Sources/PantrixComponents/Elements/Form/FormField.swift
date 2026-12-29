import Observation
import SwiftUI
import UIKit

/// One field of a form: its value, what is wrong with it, and whether a person has been at it.
///
/// A component takes it whole, `PantrixTextField(field: email, …)`, and shows its value and its error. Something of an
/// app's own binds to `value` and says that it is the field with `.pantrixFormField(_:)`.
@Observable
@MainActor
public final class PantrixFormField<Value> {
    /// The field's name in its form, and its component's automation key.
    public let id: String

    /// What the field holds. Once a person has been at it, a new value is checked as it comes.
    public var value: Value {
        didSet { if touched, !isSettling { validate() } }
    }

    /// What is wrong with the value, or nil. It is set once the field is left or the form is submitted, and not while a
    /// person writes for the first time.
    public private(set) var error: String?

    /// Whether a person has been at the field and left it, or has submitted the form.
    public internal(set) var touched = false

    @ObservationIgnored private let initial: Value
    @ObservationIgnored private var rules: [PantrixRule<Value>]
    /// What the component itself holds a value to: the limit of a text area that may be passed. Nil while the component
    /// is off the screen or disabled, where nobody can put it right.
    var componentRule: PantrixRule<Value>? {
        didSet { if error != nil { validate() } }
    }
    /// What is wrong with what is typed where it makes no value: half a date, or a day out of its bounds. The value is
    /// nil then as if nothing had been typed, and only the component knows better. Nil too while the component is off
    /// the screen or disabled.
    var typedProblem: String? {
        // It is shown once the field is left. An error that is shown is the one of what is typed now, however.
        didSet { if error != nil { validate() } }
    }
    /// How many times the field was put back. What is typed and makes no value goes with it, and the value, nil before
    /// and after, does not tell.
    private(set) var resets = 0
    @ObservationIgnored private var isSettling = false
    /// Where the field stands on the screen, while it stands there.
    @ObservationIgnored weak var place: FormFieldPlace?

    init(id: String, initial: Value, rules: [PantrixRule<Value>]) {
        self.id = id
        self.initial = initial
        self.rules = rules
        value = initial
    }

    /// Says that a person has left the field: from now on it shows what is wrong with it.
    public func onFocusLost() {
        touched = true
        validate()
    }

    /// Checks the value and shows what is wrong with it.
    ///
    /// - Returns: Whether nothing is.
    @discardableResult
    public func validate() -> Bool {
        let found = problem
        if error != found { error = found }
        return found == nil
    }

    /// Whether nothing is wrong with the value, without showing it.
    public func isValid() -> Bool { problem == nil }

    /// Puts another value in the field, as if nobody had been at it.
    ///
    /// - Parameter newValue: The value.
    public func reset(_ newValue: Value) {
        isSettling = true
        value = newValue
        isSettling = false
        touched = false
        error = nil
        typedProblem = nil
        resets += 1
    }

    /// Takes the rules the form was given this time, whose words may be another language's by now.
    func take(_ rules: [PantrixRule<Value>]) {
        self.rules = rules
        // Not in the middle of drawing the form, which reads the error.
        if error != nil, error != problem { Task { validate() } }
    }

    private var problem: String? {
        for rule in rules { if let problem = rule.check(value) { return problem } }
        return componentRule?.check(value) ?? typedProblem
    }
}

/// A field whatever it holds, as its form keeps it.
@MainActor
protocol AnyFormField: AnyObject {
    var id: String { get }
    var error: String? { get }
    var touched: Bool { get set }
    var place: FormFieldPlace? { get set }
    var typedProblem: String? { get set }
    var resets: Int { get }
    func validate() -> Bool
    func isValid() -> Bool
    func onFocusLost()
    func resetToInitial()
}

extension PantrixFormField: AnyFormField {
    func resetToInitial() { reset(initial) }
}

/// Where a field stands on the screen: what puts the focus on it and brings it into view.
@MainActor
final class FormFieldPlace {
    weak var view: UIView?
    var focus: () -> Void = {}

    /// Scrolls what the field stands in, so that the whole of it is seen.
    func show() {
        guard let view else { return }
        var around = view.superview
        while let next = around, !(next is UIScrollView) { around = next.superview }
        guard let scroll = around as? UIScrollView else { return }
        var field = view.convert(view.bounds, to: scroll)
        field.size.width = max(1, field.width)
        scroll.scrollRectToVisible(field, animated: true)
    }
}

extension View {
    /// Makes the view a form's field, so that a submit that finds it in error puts the focus on it and brings it into
    /// view.
    ///
    /// The library's own components do this by themselves when they are given a field.
    ///
    /// - Parameter field: The field.
    public func pantrixFormField<Value>(_ field: PantrixFormField<Value>) -> some View {
        modifier(FormFieldModifier(field: field))
    }

    /// Makes a component a form's field where it was given one.
    @ViewBuilder
    func formField(_ field: (any AnyFormField)?) -> some View {
        if let field { modifier(FormFieldModifier(field: field)) } else { self }
    }
}

private struct FormFieldModifier: ViewModifier {
    let field: any AnyFormField
    @State private var place = FormFieldPlace()
    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        content.focused($isFocused).modifier(FormFieldAnchor(field: field, place: place) { isFocused = true })
    }
}

/// Tells a form's field where it stands and how it takes the focus.
struct FormFieldAnchor: ViewModifier {
    let field: (any AnyFormField)?
    let place: FormFieldPlace
    let focus: () -> Void

    func body(content: Content) -> some View {
        content
            // Of no width, as `ImageRenderer` draws a sign in its place.
            .background(alignment: .leading) {
                PlaceView(place: place).frame(width: 0).accessibilityHidden(true).allowsHitTesting(false)
            }
            .onChange(of: field.map(ObjectIdentifier.init), initial: true) {
                place.focus = focus
                field?.place = place
            }
            .onDisappear { if field?.place === place { field?.place = nil } }
    }
}

private struct PlaceView: UIViewRepresentable {
    let place: FormFieldPlace

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        place.view = view
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}
