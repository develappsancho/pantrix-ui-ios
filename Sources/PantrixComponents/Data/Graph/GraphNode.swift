import CoreGraphics

/// A card of a `PantrixGraph`: what the graph lays out, links and lets the reader choose. What the card shows is the
/// graph's own content closure, drawn for this node inside the frame the graph gives it.
public struct PantrixGraphNode: Hashable, Sendable {
    /// What the node is told by: its links, the chosen key and the open ones name it. No two nodes have one key.
    public var key: String
    /// What a screen reader says for the card, which it hears as one thing.
    public var label: String
    /// How large the card is, or nil to be as large as its content asks to be.
    ///
    /// Given, the graph makes the card only while it is in view, which a graph of thousands of cards needs. A card
    /// without one is made while it is shown, in view or not.
    public var size: CGSize?
    /// The card's own automation key, where its `key` is not one a test should name.
    public var tagKey: String?

    /// - Parameters:
    ///   - key: What the node is told by. No two nodes of a graph have one key.
    ///   - label: What a screen reader says for the card.
    ///   - size: How large the card is, or nil to be as large as its content asks to be.
    ///   - tagKey: The card's own automation key, in place of its `key`.
    public init(key: String, label: String, size: CGSize? = nil, tagKey: String? = nil) {
        self.key = key
        self.label = label
        self.size = size
        self.tagKey = tagKey
    }
}

/// A link of a `PantrixGraph` from one node to another: what lays the nodes out, the one it comes from before the one
/// it goes to, and what is drawn between them. One that closes a circle is drawn backwards and lays nothing out.
public struct PantrixGraphLink: Hashable, Sendable {
    /// The key of the node the link comes from: the parent, in a tree.
    public var from: String
    /// The key of the node the link goes to: the child, in a tree.
    public var to: String
    /// What is written beside the card the link goes to, over the link: a key, an index, the name of a relation.
    public var label: String?

    /// - Parameters:
    ///   - from: The key of the node the link comes from.
    ///   - to: The key of the node the link goes to.
    ///   - label: What is written beside the card the link goes to, over the link.
    public init(from: String, to: String, label: String? = nil) {
        self.from = from
        self.to = to
        self.label = label
    }
}

/// Which way a `PantrixGraph` goes from a node to the nodes it links to.
public enum PantrixGraphDirection: CaseIterable, Hashable, Sendable {
    /// From the side lines start at to the side they end at: right to left in Arabic. For a wide view.
    case startToEnd
    /// From the top down. For a narrow view, a phone's.
    case topToBottom
}

/// What a `PantrixGraph`'s ground shows behind its cards.
public enum PantrixGraphGround: CaseIterable, Hashable, Sendable {
    /// A grid of fine dots, which moves and grows with the cards.
    case dots
    /// The ground's colour alone.
    case plain
}

/// How a `PantrixGraph` draws a link between two cards.
public enum PantrixGraphLinkShape: CaseIterable, Hashable, Sendable {
    /// A soft curve that leaves one card and comes to the other along the way the graph goes.
    case curve
    /// Straight lines at right angles, their corners rounded: an organisation chart's.
    case elbow
    /// A straight line from one card to the other.
    case straight
}

/// What moves a `PantrixGraph` by touch: one finger, or two. A trackpad, a wheel and the keys move it the same with
/// either, and two fingers look closer and further off.
public enum PantrixGraphPanning: CaseIterable, Hashable, Sendable {
    /// One finger moves the graph: for one that fills its screen or a pane.
    case oneFinger
    /// Two fingers move the graph, and one scrolls the page as if the graph were a picture on it.
    case twoFingers
}
