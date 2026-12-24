import CoreGraphics

// `PantrixIcon(.check)` reads them, and `PantrixVector.check.fill(…)` draws one as any shape.

/// The icons a component library cannot do without: a select's chevron, a dialog's close, an alert's status marks.
///
/// Without them those components are broken, not unstyled, and an alert whose tone only its colour tells says nothing
/// to anyone who cannot see the colour. A few more are for an app's own screens. Nine are drawn filled as well, for the
/// destination an app is at in a navigation bar whose others are outlined: `home`, `bell`, `grid`, `inbox`, `star`,
/// `folder`, `person`, `calendar` and `settings`, each with `Filled` after its name. The six that point back or
/// forward, `chevronForward`, `chevronBack`, `firstPage`, `lastPage`, `arrowBack` and `arrowForward`, turn round in a
/// language written from the right; the rest read the same in every language.
extension PantrixVector {
    /// Confirmation. Symmetrical in meaning, so it never mirrors.
    public static let check = PantrixVector(
        "check",
        .line("M 5 12.5 L 10 17.5 L 19 6.5")
    )

    /// Closing or dismissing: a dialog, a sheet, a chip.
    public static let close = PantrixVector(
        "close",
        .line("M 6 6 L 18 18 M 18 6 L 6 18")
    )

    /// What opens below: a select's or an accordion's chevron. Never mirrors.
    public static let chevronDown = PantrixVector(
        "chevronDown",
        .line("M 6 9.5 L 12 15.5 L 18 9.5")
    )

    /// Points along the reading direction, so it mirrors in RTL.
    public static let chevronForward = PantrixVector(
        "chevronForward",
        isMirrored: true,
        .line("M 9.5 6 L 15.5 12 L 9.5 18")
    )

    /// Points against the reading direction, so it mirrors in RTL: a pagination's previous page.
    public static let chevronBack = PantrixVector(
        "chevronBack",
        isMirrored: true,
        .line("M 14.5 6 L 8.5 12 L 14.5 18")
    )

    /// Back to where a row of pages starts: `chevronBack` against a bar, a pagination's first page. Mirrors in RTL.
    public static let firstPage = PantrixVector(
        "firstPage",
        isMirrored: true,
        .line("M 7 6 L 7 18 M 17 6 L 11 12 L 17 18")
    )

    /// On to where a row of pages ends: `chevronForward` against a bar, a pagination's last page. Mirrors in RTL.
    public static let lastPage = PantrixVector(
        "lastPage",
        isMirrored: true,
        .line("M 17 6 L 17 18 M 7 6 L 13 12 L 7 18")
    )

    /// Back to the previous screen, by an arrow and not by the chevron iOS draws; mirrors in RTL.
    public static let arrowBack = PantrixVector(
        "arrowBack",
        isMirrored: true,
        .line("M 19 12 L 5 12 M 11 6 L 5 12 L 11 18")
    )

    /// On to what comes next, as `arrowBack` returns: the arrow between a range's two ends. Mirrors in RTL.
    public static let arrowForward = PantrixVector(
        "arrowForward",
        isMirrored: true,
        .line("M 5 12 L 19 12 M 13 6 L 19 12 L 13 18")
    )

    /// A page of a calendar: a date picker's field. Never mirrors.
    public static let calendar = PantrixVector(
        "calendar",
        .line("M 4 5 L 20 5 L 20 20 L 4 20 Z"),
        .line("M 4 10 L 20 10 M 8 3 L 8 7 M 16 3 L 16 7")
    )

    /// A clock's face, its hands at the hour and a little past it: a time picker's field. A clock turns the same way in
    /// every language, so it never mirrors.
    public static let clock = PantrixVector(
        "clock",
        .ring(12, 12, 9),
        .line("M 12 7 L 12 12 L 15 14")
    )

    /// Doing it again: a three-quarter turn, clockwise from the right and around to its head at the top right. A turn
    /// to the right reads the same in every language, so it never mirrors.
    public static let refresh = PantrixVector(
        "refresh",
        .line(
            """
            M 20 12 L 19.39 15.06 L 17.66 17.66 L 15.06 19.39 L 12 20 L 8.94 19.39 L 6.34 17.66 L 4.61 15.06 L 4 \
            12 L 4.61 8.94 L 6.34 6.34 L 8.94 4.61 L 12 4 L 15.06 4.61 L 17.66 6.34 L 20 8.44 M 20 4 L 20 8.44 L \
            15.56 8.44
            """
        )
    )

    /// Showing more: a lens with a minus in it, which widens a range. A lens is held the same way in every language, so
    /// it never mirrors.
    public static let zoomOut = PantrixVector(
        "zoomOut",
        .ring(10.5, 10.5, 6.5),
        .line("M 15.1 15.1 L 20 20 M 7.5 10.5 L 13.5 10.5")
    )

    /// Showing less: `zoomOut`'s lens with a plus, which narrows the range. Never mirrors.
    public static let zoomIn = PantrixVector(
        "zoomIn",
        .ring(10.5, 10.5, 6.5),
        .line("M 15.1 15.1 L 20 20 M 7.5 10.5 L 13.5 10.5 M 10.5 7.5 L 10.5 13.5")
    )

    /// Showing all of something at once, as large as it fits: four corners round a frame, as a view that fits what it
    /// holds closes in on it. Never mirrors.
    public static let fitScreen = PantrixVector(
        "fitScreen",
        .line(
            """
            M 4 9 L 4 4 L 9 4 M 15 4 L 20 4 L 20 9 M 20 15 L 20 20 L 15 20 M 9 20 L 4 20 L 4 15 M 9 9 L 15 9 L \
            15 15 L 9 15 L 9 9
            """
        )
    )

    /// Something folded away: the pages a breadcrumb trail or a pagination leaves out. Never mirrors.
    public static let moreHorizontal = PantrixVector(
        "moreHorizontal",
        .dot(6, 12, 1.5),
        .dot(12, 12, 1.5),
        .dot(18, 12, 1.5)
    )

    /// Indeterminate or partly selected.
    public static let minus = PantrixVector(
        "minus",
        .line("M 6 12 L 18 12")
    )

    /// The menu a drawer opens: three lines, the mark every platform uses for it.
    public static let menu = PantrixVector(
        "menu",
        .line("M 4 7 L 20 7 M 4 12 L 20 12 M 4 17 L 20 17")
    )

    /// Add. `minus`'s line with the upright it is missing.
    public static let plus = PantrixVector(
        "plus",
        .line("M 6 12 L 18 12 M 12 6 L 12 18")
    )

    /// Information: an "i" in a circle, its dot at the top, the mark `error` turns upside down.
    public static let info = PantrixVector(
        "info",
        .ring(12, 12, 9),
        .line("M 12 11 L 12 16"),
        .dot(12, 7.75, 1.25)
    )

    /// Success: a tick in a circle.
    public static let success = PantrixVector(
        "success",
        .ring(12, 12, 9),
        .line("M 8 12.5 L 11 15.5 L 16 9.5")
    )

    /// Warning: an exclamation mark in a triangle, the one status icon with a different outline.
    public static let warning = PantrixVector(
        "warning",
        .line("M 12 3.5 L 21.5 20 L 2.5 20 Z"),
        .line("M 12 9.5 L 12 14"),
        .dot(12, 17, 1.25)
    )

    /// Error: an exclamation mark in a circle, its dot at the bottom.
    public static let error = PantrixVector(
        "error",
        .ring(12, 12, 9),
        .line("M 12 7.5 L 12 12.75"),
        .dot(12, 16.25, 1.25)
    )

    /// A tray with a notch in its rim: an inbox.
    public static let inbox = PantrixVector(
        "inbox",
        .line("M 4 13 L 7 5 L 17 5 L 20 13 L 20 19 L 4 19 Z M 4 13 L 9 13 L 10 15.5 L 14 15.5 L 15 13 L 20 13")
    )

    /// A five-pointed star: something marked as a favourite.
    public static let star = PantrixVector(
        "star",
        .line(starOutline)
    )

    /// A folder.
    public static let folder = PantrixVector(
        "folder",
        .line(folderOutline)
    )

    /// A head and shoulders: a person, an account.
    public static let person = PantrixVector(
        "person",
        .ring(12, 8, 3.5),
        .line(shoulders)
    )

    /// A lens and its handle: a search. A lens is held the same way in every language, so it never mirrors.
    public static let search = PantrixVector(
        "search",
        .ring(10.5, 10.5, 6.5),
        .line("M 15.5 15.5 L 20 20")
    )

    /// An arrow down onto a line: taking something out of the app as a file. Never mirrors.
    public static let download = PantrixVector(
        "download",
        .line("M 12 4 L 12 15 M 7 10 L 12 15 L 17 10 M 5 20 L 19 20")
    )

    /// An arrow up from a line: taking a file into the app. Never mirrors.
    public static let upload = PantrixVector(
        "upload",
        .line("M 12 15 L 12 4 M 7 9 L 12 4 L 17 9 M 5 20 L 19 20")
    )

    /// A sheet with its upper corner folded: a file. The fold is at the upper right in every language, as a page's is
    /// in a file manager, so it never mirrors.
    public static let file = PantrixVector(
        "file",
        .line("M 6 3 L 14 3 L 19 8 L 19 21 L 6 21 Z M 14 3 L 14 8 L 19 8")
    )

    /// Two sheets, one behind the other: copying, of a code block or of a link. The sheet behind shows at the upper
    /// left in every language, so it never mirrors.
    public static let copy = PantrixVector(
        "copy",
        .line(
            """
            M 11.5 9 L 17.5 9 a 2.5 0 1 2.5 2.5 L 20 17.5 a 2.5 0 1 -2.5 2.5 L 11.5 20 a 2.5 0 1 -2.5 -2.5 L 9 \
            11.5 a 2.5 0 1 2.5 -2.5 Z
            """
        ),
        .line("M 15 5 L 6.5 5 a 2.5 0 0 -2.5 2.5 L 4 15")
    )

    /// An eye: showing what is hidden, the text of a secure text field. It is the same eye in every language.
    public static let eye = PantrixVector("eye", parts: eyeParts)

    /// `eye` with a line through it: hiding the text again. The eye stops short of the line on either side, so that the
    /// line is read as one drawn across the eye and not as part of it.
    public static let eyeOff = PantrixVector(
        "eyeOff",
        parts: eyeParts,
        gap: "M 0 0 L 3.2 0 L 24 20.8 L 24 24 L 20.8 24 L 0 3.2 Z",
        partsOverTheGap: [.line("M 4 4 L 20 20")]
    )

    /// Two upright bars: stopping what moves by itself for a while.
    public static let pause = PantrixVector(
        "pause",
        .line("M 9 6 L 9 18 M 15 6 L 15 18")
    )

    /// A triangle that points to the right: letting what was stopped move again. A player's button points the same way
    /// in every language, so it never mirrors.
    public static let play = PantrixVector(
        "play",
        .line("M 8 5.5 L 18.5 12 L 8 18.5 Z")
    )

    /// A picture in a frame, a sun over a hill: an image, or a value that is one, as a picture's address in a document.
    /// It is the same picture in every language, so it never mirrors.
    public static let image = PantrixVector(
        "image",
        .line("M 5 3 L 19 3 a 2 0 1 2 2 L 21 19 a 2 0 1 -2 2 L 5 21 a 2 0 1 -2 -2 L 3 5 a 2 0 1 2 -2 Z"),
        .ring(9, 9, 2),
        .line("M 21 15 L 16 10 L 5 21")
    )

    /// An arrow out of the upper corner of a box: a link that opens outside the app, in a browser or another app. It
    /// points to the upper right in every language, as a link's mark does on a page, so it never mirrors.
    public static let externalLink = PantrixVector(
        "externalLink",
        .line("M 18 14 L 18 20 L 4 20 L 4 6 L 10 6 M 14 3 L 21 3 L 21 10 M 21 3 L 11 13")
    )

    /// The previous of a list read from the top: a search's previous match, a list scrolled up. Never mirrors.
    public static let chevronUp = PantrixVector(
        "chevronUp",
        .line("M 6 14.5 L 12 8.5 L 18 14.5")
    )

    /// What is written in a language: code, a format, a type. Code reads from the left everywhere: it never mirrors.
    public static let code = PantrixVector(
        "code",
        .line("M 8 7 L 3.5 12 L 8 17 M 16 7 L 20.5 12 L 16 17 M 13.5 5 L 10.5 19")
    )

    /// An app's settings: a wheel with eight teeth round a hole.
    public static let settings = PantrixVector(
        "settings",
        .line(gear),
        .ring(12, 12, 3)
    )

    /// A light appearance: a sun with eight rays.
    public static let sun = PantrixVector(
        "sun",
        .ring(12, 12, 4),
        .line(
            """
            M 19 12 L 21.5 12 M 16.9497 16.9497 L 18.7175 18.7175 M 12 19 L 12 21.5 M 7.0503 16.9497 L 5.2825 \
            18.7175 M 5 12 L 2.5 12 M 7.0503 7.0503 L 5.2825 5.2825 M 12 5 L 12 2.5 M 16.9497 7.0503 L 18.7175 \
            5.2825
            """
        )
    )

    /// A dark appearance: a crescent.
    public static let moon = PantrixVector(
        "moon",
        .line("M 11.5 3.5 a 8.5 1 0 9 9"),
        .line("M 20.5 12.5 a 6.5 0 1 -9 -9")
    )

    /// A paste from the clipboard: a board, and the clip at its top.
    public static let clipboard = PantrixVector(
        "clipboard",
        .line("M 16 4 L 17 4 a 2 0 1 2 2 L 19 19 a 2 0 1 -2 2 L 7 21 a 2 0 1 -2 -2 L 5 6 a 2 0 1 2 -2 L 8 4"),
        .line("M 9 2 L 15 2 a 1 0 1 1 1 L 16 5 a 1 0 1 -1 1 L 9 6 a 1 0 1 -1 -1 L 8 3 a 1 0 1 1 -1 Z")
    )

    /// What was opened or done before: a clock's hands in a face whose edge turns back, against the clock, to an
    /// arrow's head at its upper left. It never mirrors: a clock turns one way in every language.
    public static let history = PantrixVector(
        "history",
        .line("M 4 12 a 8 1 0 2.34 -5.66"),
        .line("M 6.34 2.34 L 6.34 6.34 L 10.34 6.34 M 12 8 L 12 12 L 15 14")
    )

    /// Throwing away: a bin, its lid and its handle.
    public static let delete = PantrixVector(
        "delete",
        .line("M 4 6.5 L 20 6.5 M 10 10.5 L 10 17 M 14 10.5 L 14 17"),
        .line("M 6 6.5 L 6 19 a 2 0 0 2 2 L 16 21 a 2 0 0 2 -2 L 18 6.5"),
        .line("M 9 6.5 L 9 4.5 a 1.5 0 1 1.5 -1.5 L 13.5 3 a 1.5 0 1 1.5 1.5 L 15 6.5")
    )

    /// Sending to another app or person: three points, the first joined to the other two. Never mirrors.
    public static let share = PantrixVector(
        "share",
        .ring(18, 5.5, 2.5),
        .ring(6, 12, 2.5),
        .ring(18, 18.5, 2.5),
        .line("M 8.2 10.81 L 15.8 6.69 M 8.2 13.19 L 15.8 17.31")
    )

    /// A house: where an app starts.
    public static let home = PantrixVector(
        "home",
        .line("M 4 11 L 12 4 L 20 11 M 6 9.5 L 6 20 L 18 20 L 18 9.5 M 10 20 L 10 14 L 14 14 L 14 20")
    )

    /// `home` filled, its door left open: the destination an app is at.
    public static let homeFilled = PantrixVector(
        "homeFilled",
        .line("M 4 11 L 12 4 L 20 11"),
        .solid("M 6 9.5 L 12 4.25 L 18 9.5 L 18 20 L 15 20 L 15 14 L 9 14 L 9 20 L 6 20 Z")
    )

    /// A bell: what the app has to tell, its notifications.
    public static let bell = PantrixVector("bell", parts: [.line(bellBody)] + bellLines)

    /// `bell` filled: the destination an app is at.
    public static let bellFilled = PantrixVector("bellFilled", parts: [.solid(bellBody + " Z")] + bellLines)

    /// Four squares: everything there is, side by side.
    public static let grid = PantrixVector("grid", .line(squares))

    /// `grid` filled: the destination an app is at.
    public static let gridFilled = PantrixVector("gridFilled", .solid(squares))

    /// `inbox` with its tray filled: the destination an app is at.
    public static let inboxFilled = PantrixVector(
        "inboxFilled",
        .line("M 4 13 L 7 5 L 17 5 L 20 13"),
        .solid("M 4 13 L 9 13 L 10 15.5 L 14 15.5 L 15 13 L 20 13 L 20 19 L 4 19 Z")
    )

    /// `star` filled: what is marked already, or the destination an app is at.
    public static let starFilled = PantrixVector("starFilled", .solid(starOutline))

    /// `folder` filled: the destination an app is at.
    public static let folderFilled = PantrixVector("folderFilled", .solid(folderOutline))

    /// `person` filled: the destination an app is at.
    public static let personFilled = PantrixVector(
        "personFilled",
        .dot(12, 8, 4.5),
        .solid(shoulders + " Z")
    )

    /// `calendar` with its days filled: the destination an app is at.
    public static let calendarFilled = PantrixVector(
        "calendarFilled",
        .line("M 4 10 L 4 5 L 20 5 L 20 10 M 8 3 L 8 7 M 16 3 L 16 7"),
        .solid("M 4 10 L 20 10 L 20 20 L 4 20 Z")
    )

    /// `settings` filled, its hole left open: the destination an app is at.
    public static let settingsFilled = PantrixVector(
        "settingsFilled",
        .solid(gear, hole: .init(x: 12, y: 12, radius: 3))
    )

    private static let starOutline =
        """
        M 12 3.5 L 14.35 9.26 L 20.56 9.72 L 15.8 13.74 L 17.29 19.78 L 12 16.5 L 6.71 19.78 L 8.2 13.74 L \
        3.44 9.72 L 9.65 9.26 Z
        """

    private static let folderOutline = "M 3.5 6 L 9.5 6 L 11.5 8.5 L 20.5 8.5 L 20.5 18.5 L 3.5 18.5 Z"

    /// Open at their foot.
    private static let shoulders = "M 5 20 C 5 15.5 8.5 13 12 13 C 15.5 13 19 15.5 19 20"

    /// A wheel with eight teeth.
    private static let gear =
        """
        M 10.1883 5.2385 L 10.5139 2.617 L 13.4861 2.617 L 13.8117 5.2385 L 15.5 5.9378 L 17.584 4.3143 L \
        19.6857 6.416 L 18.0622 8.5 L 18.7615 10.1883 L 21.383 10.5139 L 21.383 13.4861 L 18.7615 13.8117 L \
        18.0622 15.5 L 19.6857 17.584 L 17.584 19.6857 L 15.5 18.0622 L 13.8117 18.7615 L 13.4861 21.383 L \
        10.5139 21.383 L 10.1883 18.7615 L 8.5 18.0622 L 6.416 19.6857 L 4.3143 17.584 L 5.9378 15.5 L \
        5.2385 13.8117 L 2.617 13.4861 L 2.617 10.5139 L 5.2385 10.1883 L 5.9378 8.5 L 4.3143 6.416 L 6.416 \
        4.3143 L 8.5 5.9378 Z
        """

    /// Open at its foot.
    private static let bellBody = "M 6 16.5 L 6 11 a 6 0 1 12 0 L 18 16.5"

    /// What the bell hangs from, the rim it stands on and the clapper under it.
    private static let bellLines: [PantrixVector.Part] = [
        .line("M 12 3 L 12 5 M 4 16.5 L 20 16.5"), .line("M 10 19.5 a 2 0 0 4 0")
    ]

    private static let squares =
        """
        M 5.5 4 L 9 4 a 1.5 0 1 1.5 1.5 L 10.5 9 a 1.5 0 1 -1.5 1.5 L 5.5 10.5 a 1.5 0 1 -1.5 -1.5 L 4 5.5 a \
        1.5 0 1 1.5 -1.5 Z M 15 4 L 18.5 4 a 1.5 0 1 1.5 1.5 L 20 9 a 1.5 0 1 -1.5 1.5 L 15 10.5 a 1.5 0 1 \
        -1.5 -1.5 L 13.5 5.5 a 1.5 0 1 1.5 -1.5 Z M 5.5 13.5 L 9 13.5 a 1.5 0 1 1.5 1.5 L 10.5 18.5 a 1.5 0 \
        1 -1.5 1.5 L 5.5 20 a 1.5 0 1 -1.5 -1.5 L 4 15 a 1.5 0 1 1.5 -1.5 Z M 15 13.5 L 18.5 13.5 a 1.5 0 1 \
        1.5 1.5 L 20 18.5 a 1.5 0 1 -1.5 1.5 L 15 20 a 1.5 0 1 -1.5 -1.5 L 13.5 15 a 1.5 0 1 1.5 -1.5 Z
        """

    private static let eyeParts: [PantrixVector.Part] = [
        .line("M 2.5 12 C 5 7.5 8.5 5.5 12 5.5 C 15.5 5.5 19 7.5 21.5 12"),
        .line("M 2.5 12 C 5 16.5 8.5 18.5 12 18.5 C 15.5 18.5 19 16.5 21.5 12"),
        .ring(12, 12, 3)
    ]

    /// A column that sorts while the rows are not in its order: up and down.
    package static let sortBothWays = PantrixVector(
        "sortBothWays",
        .line("M 7 9 L 12 4 L 17 9 M 7 15 L 12 20 L 17 15")
    )

    /// The signs of a code editor's own keys: Tab, an arrow up to a bar; undo, an arrow back from a turn; and redo.
    package static let codeTab = PantrixVector("codeTab", .line("M 4 12 L 16 12 M 12 8 L 16 12 L 12 16 M 20 6 L 20 18"))
    package static let codeUndo = PantrixVector(
        "codeUndo",
        .line("M 9 4 L 4 9 L 9 14 M 4 9 L 14.5 9 a 5.5 0 1 5.5 5.5 M 20 14.5 a 5.5 0 1 -5.5 5.5 L 11 20")
    )
    package static let codeRedo = PantrixVector(
        "codeRedo",
        .line("M 15 4 L 20 9 L 15 14 M 20 9 L 9.5 9 a 5.5 0 0 -5.5 5.5 M 4 14.5 a 5.5 0 0 5.5 5.5 L 13 20")
    )

    /// Every icon of this set, in the order it is documented: for a gallery, a picker or a test.
    public static let all = [
        check, close, chevronDown, chevronForward, chevronBack, firstPage, lastPage, arrowBack, arrowForward,
        calendar, clock, refresh, zoomOut, zoomIn, fitScreen, moreHorizontal, minus, menu, plus, info, success,
        warning, error, inbox, star, folder, person, search, download, upload, file, copy, eye, eyeOff, pause, play,
        image, externalLink, chevronUp, code, settings, sun, moon, clipboard, history, delete, share, home,
        homeFilled, bell, bellFilled, grid, gridFilled, inboxFilled, starFilled, folderFilled, personFilled,
        calendarFilled, settingsFilled
    ]
}
