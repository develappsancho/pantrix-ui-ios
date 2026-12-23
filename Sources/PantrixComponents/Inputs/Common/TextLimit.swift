/// What an edit that passes a text area's limit does.
public enum PantrixTextLimit: CaseIterable, Hashable, Sendable {
    /// The edit is taken, and the field shows that the text is too long: the count says in words how far past the limit
    /// it is. A paste is kept whole, for a person to cut where they choose. A form the field is bound to is not
    /// submitted while its text is past the limit.
    case allow
    /// The edit is turned down whole: typing stops at the limit, and a paste that does not fit is not put in.
    case block
}
