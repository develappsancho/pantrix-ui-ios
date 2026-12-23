/// Keeps what a view is made of in one place, which the view points at.
///
/// SwiftUI copies a view each time it makes one, by code of the view's own. A view that is another one with some forty
/// values and only hands it on, as each text field hands on its `FieldCore`, would have all of that code again.
@propertyWrapper
struct Kept<Value> {
    private final class Place {
        let value: Value

        init(_ value: Value) { self.value = value }
    }

    private var place: Place

    init(wrappedValue: Value) { place = Place(wrappedValue) }

    var wrappedValue: Value {
        get { place.value }
        set { place = Place(newValue) }
    }
}
