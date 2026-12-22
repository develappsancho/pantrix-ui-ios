import Observation
import SwiftUI

/// A form's fields and its submission: which field to go to when something is wrong, whether a submit is under way, and
/// what the return key does.
///
/// ```swift
/// @State private var form = PantrixFormState()
///
/// var body: some View {
///     let email = form.field("email", "", .notBlank(String(localized: "Required")))
///     PantrixTextField(field: email, label: String(localized: "Email"))
///     PantrixButton(String(localized: "Sign in"), form: form) { signIn(email.value) }
/// }
/// ```
@Observable
@MainActor
public final class PantrixFormState {
    /// Whether a submit is under way. A button that is given the form shows it and takes no second press meanwhile.
    public private(set) var isSubmitting = false

    @ObservationIgnored private var fields: [any AnyFormField] = []
    /// How many fields there have been: what depends on all of them is looked at again when one more comes.
    private var count = 0
    @ObservationIgnored private var submitHandler: (() -> Void)?

    /// A form with no field yet: `field(_:_:_:)` makes each as the form is drawn.
    public init() {}

    /// The names of the form's fields, in the order they were made: the first one in error takes the focus on a submit.
    public var fieldIDs: [String] {
        _ = count
        return fields.map(\.id)
    }

    /// Whether every field's value is right, without showing what is wrong.
    public var isValid: Bool {
        _ = count
        return fields.allSatisfy { $0.isValid() }
    }

    /// The form's field of a name, made the first time it is asked for. Ask for it where the form is drawn, so that its
    /// messages are in the language of the screen.
    ///
    /// - Parameters:
    ///   - id: The field's name, and its component's automation key.
    ///   - initial: What it holds at first, and after a reset.
    ///   - rules: What its value is held to. The first that finds something wrong says it.
    public func field<Value>(_ id: String, _ initial: Value, _ rules: PantrixRule<Value>...) -> PantrixFormField<Value>
    {
        if let known = fields.first(where: { $0.id == id }) {
            guard let field = known as? PantrixFormField<Value> else {
                preconditionFailure("The form's field \"\(id)\" holds something else than \(Value.self)")
            }
            field.take(rules)
            return field
        }
        let field = PantrixFormField(id: id, initial: initial, rules: rules)
        fields.append(field)
        // Not in the middle of drawing the form.
        Task { count = fields.count }
        return field
    }

    /// Checks every field and shows what is wrong with each, all at once and not one a press.
    ///
    /// - Returns: Whether nothing is wrong.
    @discardableResult
    public func validateAll() -> Bool {
        fields.reduce(true) { isValid, field in
            field.touched = true
            return field.validate() && isValid
        }
    }

    /// Puts the focus on the first field in error and brings it into view. One that takes no focus, a check box or a
    /// select, is brought into view all the same, and one that is not on the screen is passed over.
    ///
    /// - Returns: Whether there was one.
    @discardableResult
    public func focusFirstError() -> Bool {
        guard let place = fields.first(where: { $0.error != nil && $0.place != nil })?.place else { return false }
        place.focus()
        place.show()
        return true
    }

    /// Checks the form and, if nothing is wrong, runs the submission, while `isSubmitting` holds. A second one that is
    /// asked for meanwhile does nothing.
    ///
    /// - Parameter submission: What is done with the form's values.
    public func submit(_ submission: () async throws -> Void) async rethrows {
        guard !isSubmitting else { return }
        guard validateAll() else {
            focusFirstError()
            return
        }
        isSubmitting = true
        defer { isSubmitting = false }
        try await submission()
    }

    /// Puts every field back to what it held at first, as if nobody had been at it. A field that is no longer on the
    /// screen is forgotten.
    public func reset() {
        let isDrawn = fields.contains { $0.place != nil }
        if isDrawn { fields.removeAll { $0.place == nil } }
        fields.forEach { $0.resetToInitial() }
        count = fields.count
    }

    /// Does what the form's button does: what the last field's return key asks for.
    public func requestSubmit() { submitHandler?() }

    fileprivate func setSubmitHandler(_ handler: (() -> Void)?) { submitHandler = handler }
}

extension View {
    /// Says what submits a form when its last field asks for it with the return key. A `PantrixButton` that is given
    /// the form does this by itself.
    ///
    /// - Parameters:
    ///   - form: The form, or nil for none.
    ///   - perform: What submits it.
    public func registerSubmit(for form: PantrixFormState?, perform: @escaping () -> Void) -> some View {
        modifier(SubmitModifier(form: form, perform: perform))
    }
}

private struct SubmitModifier: ViewModifier {
    let form: PantrixFormState?
    let perform: () -> Void

    func body(content: Content) -> some View {
        // The newest way to submit. Nothing is drawn again for it.
        form?.setSubmitHandler(perform)
        return content.onDisappear { form?.setSubmitHandler(nil) }
    }
}
