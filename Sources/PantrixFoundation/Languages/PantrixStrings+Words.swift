extension PantrixStrings {
    /// The words of a pack, a field for each.
    ///
    /// Each field starts as English's. A template has its values in braces, `{count}`, and the pack's function of a
    /// like name fills them in.
    public struct Words: Hashable, Sendable {
        /// What a spinner, a skeleton and a loading button are announced as.
        public var loading: String = "Loading"

        /// A toggle's state when it is on, as a screen reader reads it out.
        public var on: String = "On"

        /// A toggle's state when it is off, as a screen reader reads it out.
        public var off: String = "Off"

        /// A checkbox's state when some of what it stands for is chosen and some is not, as a screen reader reads it
        /// out.
        public var indeterminate: String = "Partially selected"

        /// What a control in error is announced as where it has no message of its own: a checkbox, a radio button, a
        /// switch or a select.
        public var invalidInput: String = "Invalid input"

        /// What a field that has to be filled in is said to be, "Required": what a text field or a text area that is
        /// `required` writes at the end of its label, and a screen reader hears after the label's words.
        public var required: String = "Required"

        /// What the button that closes something is called: a dialog's, a sheet's, an alert's and a snackbar's.
        public var close: String = "Close"

        /// What the button that empties a text field is called, and the one that clears a diagnostics inspector's
        /// findings.
        public var clear: String = "Clear"

        /// What a text field's counter is announced as, with `{count}` where the number of characters entered goes and
        /// `{max}` where the limit does. `characterCount` fills it in.
        public var characterCountTemplate: String = "Characters entered: {count} of {max}"

        /// What the button in a secure text field is called while the text is hidden: pressing it shows what was typed.
        public var showPassword: String = "Show password"

        /// What the same button is called while the text is shown: pressing it hides the text again.
        public var hidePassword: String = "Hide password"

        /// What the button that takes an item out is called, with `{label}` where the item's own name goes: a chip's
        /// remove button. `remove` fills it in.
        public var removeTemplate: String = "Remove {label}"

        /// What a list of choices says in place of its rows while it has none: a select with no options.
        public var noOptions: String = "No options"

        /// What a list or a code editor that is being searched says while nothing in it matches what was typed.
        public var noMatches: String = "No matches"

        /// What a field that searches a list is called, and what it shows while it is empty, where its caller gives it
        /// no words of its own.
        public var search: String = "Search"

        /// What the button that goes back to the screen before is called: a top bar's back button.
        public var back: String = "Back"

        /// The state of what is open, as a screen reader reads it out where the reader does not tell it by itself: an
        /// accordion's section, a sidebar's.
        public var expanded: String = "Expanded"

        /// The same of what is closed.
        public var collapsed: String = "Collapsed"

        /// What opening a branch of a tree, a folded value of a JSON view or a card of a graph is called, among the
        /// actions a screen reader offers on it.
        public var expand: String = "Expand"

        /// What closing it again is called, among the same actions.
        public var collapse: String = "Collapse"

        /// What a trail of the pages above the one on screen is called: a breadcrumb's row.
        public var breadcrumb: String = "Breadcrumb"

        /// The state of the page on screen in such a trail, as a screen reader reads it out.
        public var currentPage: String = "Current page"

        /// What the button that shows the pages a long trail has folded away is called.
        public var showFullPath: String = "Show full path"

        /// What the button that turns a carousel back a slide is called.
        public var previousSlide: String = "Previous slide"

        /// What the button that turns a carousel on a slide is called.
        public var nextSlide: String = "Next slide"

        /// Where a carousel is, as a screen reader reads it out, with `{position}` where the slide's number goes and
        /// `{count}` where the number of slides does. `slidePosition` fills it in.
        public var slidePositionTemplate: String = "Slide {position} of {count}"

        /// What the button that stops a carousel from turning by itself is called.
        public var pauseSlides: String = "Pause slides"

        /// What the same button is called while the carousel is stopped: it lets it turn again.
        public var playSlides: String = "Play slides"

        /// How many things a folded part holds, as a screen reader reads it out, with `{count}` where the number goes:
        /// a JSON view's closed object or array, which shows the number alone. `itemCount` fills it in.
        public var itemCountTemplate: String = "Items: {count}"

        /// What a JSON view says over a text that is not JSON, with `{line}` and `{column}` where the place it stopped
        /// reading at goes. `jsonUnreadable` fills it in.
        public var jsonUnreadableTemplate: String = "JSON could not be read: line {line}, column {column}"

        /// What the button that puts something on the clipboard is called: a JSON view's.
        public var copy: String = "Copy"

        /// What that button is called, and says, right after it has done so.
        public var copied: String = "Copied"

        /// How deep a part of a tree is, as a screen reader reads it out, with `{level}` where the number goes: a line
        /// of a JSON view, which shows it by its indent alone. `level` fills it in.
        public var levelTemplate: String = "Level {level}"

        /// What the row that moves between the pages of a long list is called: a pagination's.
        public var pagination: String = "Pagination"

        /// What the button that goes back a page in such a row is called.
        public var previousPage: String = "Previous page"

        /// What the button that goes on a page in such a row is called.
        public var nextPage: String = "Next page"

        /// What a page's button in such a row is called, with `{page}` where its number goes: the button shows the
        /// number alone. `page` fills it in.
        public var pageTemplate: String = "Page {page}"

        /// Where such a row is, as it is written between the two buttons of a row too narrow for the pages' numbers,
        /// with `{page}` where the page's number goes and `{count}` where the number of pages does. `pageOf` fills it
        /// in.
        public var pageOfTemplate: String = "Page {page} of {count}"

        /// What the button that goes to the first page of such a row is called.
        public var firstPage: String = "First page"

        /// What the button that goes to its last page is called.
        public var lastPage: String = "Last page"

        /// What stands before the choice of how many things a page of a list shows, and names that choice.
        public var perPage: String = "Per page"

        /// What stands before the field a page's number is typed in to go to it, and names that field.
        public var goToPage: String = "Go to page"

        /// The state of a table's column the rows are in the order of, smallest first, as a screen reader reads it out:
        /// a data table's header shows it by an arrow alone.
        public var sortedAscending: String = "Sorted ascending"

        /// The same of a column the rows are in the order of, largest first.
        public var sortedDescending: String = "Sorted descending"

        /// The same of a column that can be pressed for its order and is not the one the rows are in.
        public var notSorted: String = "Not sorted"

        /// Which place a column has among the columns a table is in the order of, as a screen reader reads it out, with
        /// `{position}` where the number goes: the header shows the number alone. `sortOrder` fills it in.
        public var sortOrderTemplate: String = "Sort order {position}"

        /// What the box that chooses a row of a table is called, where the row has no name of its own.
        public var selectRow: String = "Select row"

        /// What that box is called where the row has a name, with `{label}` where the name goes. `selectRow` fills it
        /// in.
        public var selectRowTemplate: String = "Select {label}"

        /// What the box in a table's header that chooses every row is called.
        public var selectAllRows: String = "Select all rows"

        /// What the button that opens what a row of a table has under it is called, where the row has no name of its
        /// own.
        public var rowDetails: String = "Details"

        /// What that button is called where the row has a name, with `{label}` where the name goes. `rowDetails` fills
        /// it in.
        public var rowDetailsTemplate: String = "Details of {label}"

        /// What a table says in place of its rows while it has none.
        public var noRows: String = "No rows"

        /// Which rows of how many a page of a table shows, as a table's foot writes it, with `{first}` and `{last}`
        /// where the first and the last row's numbers go and `{count}` where the number of all the rows does.
        /// `rowRange` fills it in.
        public var rowRangeTemplate: String = "{first}–{last} of {count}"

        /// How many rows of a table are chosen, as a bar over the table writes it, with `{count}` where the number
        /// goes. `selectedCount` fills it in.
        public var selectedCountTemplate: String = "{count} selected"

        /// What the end of a column's header in a table is called, by which a keyboard and a screen reader make the
        /// column wider and narrower, with `{label}` where the column's name goes. `columnWidth` fills it in.
        public var columnWidthTemplate: String = "Width of {label}"

        /// What a chart is called where it is given no description of its own: a screen reader says it before the names
        /// of the chart's series.
        public var chart: String = "Chart"

        /// What a flow into a node of a sankey is called, in the node's tooltip and to a screen reader, with `{label}`
        /// where the name of the node it comes from goes. `flowFrom` fills it in.
        public var flowFromTemplate: String = "From {label}"

        /// What a flow out of a node of a sankey is called, with `{label}` where the name of the node it goes to goes.
        /// `flowTo` fills it in.
        public var flowToTemplate: String = "To {label}"

        /// What the value a candle of a chart opened at is called, in the candle's tooltip and to a screen reader,
        /// before the value itself.
        public var openingValue: String = "Open"

        /// What the highest value a candle reached is called.
        public var highestValue: String = "High"

        /// What the lowest value a candle reached is called.
        public var lowestValue: String = "Low"

        /// What the value a candle closed at is called.
        public var closingValue: String = "Close"

        /// What the button that looks closer at a chart is called.
        public var zoomIn: String = "Zoom in"

        /// What the button that looks at a chart from further off is called.
        public var zoomOut: String = "Zoom out"

        /// What the button that shows all of a chart again is called.
        public var resetZoom: String = "Reset zoom"

        /// What the button that moves a chart that is looked at closer towards its start is called.
        public var scrollBack: String = "Scroll back"

        /// What the button that moves it towards its end is called.
        public var scrollForward: String = "Scroll forward"

        /// What the strip under a chart is called on which the part of the chart that is in view is marked, and moved:
        /// a screen reader says it before that part.
        public var rangeInView: String = "Range in view"

        /// A stretch from one thing to another, with `{first}` and `{last}` where their names go: how the part of a
        /// chart that is in view is said, from its first place to its last. `range` fills it in.
        public var rangeTemplate: String = "{first} to {last}"

        /// What the button that takes a chart out of the app as a file is called.
        public var exportChart: String = "Export"

        /// What a chart says while it has no value to draw: written in its plot, and to a screen reader.
        public var noData: String = "No data"

        /// What the sum of a chart's stack is called: the row a tooltip writes it in, after the stack's values.
        public var total: String = "Total"

        /// What a list says in the place of the rows it has no room for, with `{count}` where their number goes: a
        /// chart's tooltip under the rows it shows. `more` fills it in.
        public var moreTemplate: String = "+{count} more"

        /// The twelve months by their short names, January first: what `month` names a month by, and so every date
        /// these words write.
        public var monthNames: [String] = [
            "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
        ]

        /// A day of a year without the year, with `{day}` and `{month}` where the day's number and the month's name go:
        /// what a chart's axis of time writes at a day. `dayMonth` fills it in.
        public var dayMonthTemplate: String = "{month} {day}"

        /// A month of a year, with `{month}` and `{year}`. `monthYear` fills it in.
        public var monthYearTemplate: String = "{month} {year}"

        /// A day, with `{day}`, `{month}` and `{year}`. `date` fills it in.
        public var dateTemplate: String = "{month} {day}, {year}"

        /// The ten digits numbers are written in, from nought to nine: what `number` writes a number with, and so every
        /// number these words hold, those in the phrases of time among them. The Arabic pack has the digits Arabic is
        /// written with; give it the English pack's `digits` to write them as English does.
        public var digits: String = "0123456789"

        /// What stands between the whole of a quantity and its fraction: English's point, Turkish's comma. `decimal`,
        /// `compact` and `percent` write with it.
        public var decimalSeparator: String = "."

        /// What stands between each three digits of a quantity's whole, counted from its end: English's comma,
        /// Turkish's point. Empty for a language that writes its digits in one run.
        public var groupSeparator: String = ","

        /// A share of a hundred, with `{number}` where the number goes: the sign after it in English, before it in
        /// Turkish. `percent` fills it in.
        public var percentTemplate: String = "{number}%"

        /// A quantity counted in thousands, written short, with `{number}` where the number of thousands goes:
        /// `{number}K`. `compact` fills it in, as it does the three after it.
        public var thousandsTemplate: String = "{number}K"

        /// The same of a quantity counted in millions.
        public var millionsTemplate: String = "{number}M"

        /// The same of a quantity counted in thousands of millions.
        public var billionsTemplate: String = "{number}B"

        /// The same of a quantity counted in millions of millions, and of every larger one.
        public var trillionsTemplate: String = "{number}T"

        /// What a stage of a funnel is as a share of the first stage, in the stage's tooltip and to a screen reader,
        /// with `{label}` where the share, written, goes. `shareOfFirst` fills it in.
        public var shareOfFirstTemplate: String = "{label} of the first"

        /// What it is as a share of the stage before it. `shareOfPrevious` fills it in.
        public var shareOfPreviousTemplate: String = "{label} of the previous"

        /// What the one slice a pie gathers its smallest slices into is called.
        public var others: String = "Other"

        /// What the moment a Gantt chart is read at is called, over its line and to a screen reader.
        public var today: String = "Today"

        /// What a list of the app's commands is called, as a screen reader announces it when it opens: a command
        /// palette's.
        public var commands: String = "Commands"

        /// What the field that searches the app's commands shows while it is empty, where its caller gives it no words
        /// of its own.
        public var searchCommands: String = "Search commands"

        /// What a drop zone says first, where files are chosen rather than dragged in.
        public var chooseFiles: String = "Choose files"

        /// What it says under that: an iPad's drag, from another app beside it.
        public var orDropHere: String = "or drop them here"

        /// What a drop zone says while something is dragged over it.
        public var dropToAdd: String = "Drop to add"

        /// How many files a drop zone took, as a screen reader is told it, with `{count}` where the number goes.
        /// `filesAdded` fills it in.
        public var filesAddedTemplate: String = "Files added: {count}"

        /// How many it did not take, of a kind or a size it does not take. `filesRejected` fills it in.
        public var filesRejectedTemplate: String = "Files not accepted: {count}"

        /// A file's size under a thousand bytes, with `{number}` where the number goes: `{number} B`. `fileSize` fills
        /// it in, as it does the three after it.
        public var bytesTemplate: String = "{number} B"

        /// The same counted in thousands of bytes: `{number} KB`.
        public var kilobytesTemplate: String = "{number} KB"

        /// The same counted in millions of bytes.
        public var megabytesTemplate: String = "{number} MB"

        /// The same counted in thousands of millions of bytes, and of every larger size.
        public var gigabytesTemplate: String = "{number} GB"

        /// The twelve months by their full names, January first: what `longMonth` names a month by, and so a calendar's
        /// title and a day said in full.
        public var longMonthNames: [String] = [
            "January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
            "November", "December"
        ]

        /// The seven days of the week by their full names, Monday first, as ISO 8601 numbers them: what `weekday` names
        /// a day by, and so a day said in full.
        public var weekdayNames: [String] = [
            "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
        ]

        /// The same by the short names a calendar writes over its columns: `Mo`, and `Pt` in Turkish. `shortWeekday`
        /// gives them.
        public var shortWeekdayNames: [String] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

        /// A day said in full, with `{weekday}`, `{day}`, `{month}` and `{year}`: what a screen reader hears a
        /// calendar's day as. `longDate` fills it in.
        public var longDateTemplate: String = "{weekday}, {month} {day}, {year}"

        /// A month of a year with the month's full name, with `{month}` and `{year}`: a calendar's title.
        /// `longMonthYear` fills it in.
        public var longMonthYearTemplate: String = "{month} {year}"

        /// What the button that turns a calendar back a month is called.
        public var previousMonth: String = "Previous month"

        /// What the button that turns a calendar on a month is called.
        public var nextMonth: String = "Next month"

        /// What pressing a calendar's title does, as a screen reader tells it: it shows the years to choose from in
        /// place of the days.
        public var chooseYear: String = "Choose year"

        /// The state of the first day of a stretch of days on a calendar, as a screen reader reads it out.
        public var rangeStart: String = "Range start"

        /// The state of a day between its first day and its last.
        public var inRange: String = "In range"

        /// The state of its last day.
        public var rangeEnd: String = "Range end"

        /// What a time picker's column of hours is called, over it and to a screen reader.
        public var hour: String = "Hour"

        /// What its column of minutes is called.
        public var minute: String = "Minute"

        /// What its column of the two halves of the day is called, where the clock has twelve hours: `AM/PM`, and
        /// `ÖÖ/ÖS` in Turkish.
        public var period: String = "AM/PM"

        /// The half of the day before noon, as a clock of twelve hours writes it: `AM`.
        public var am: String = "AM"

        /// The half after noon: `PM`.
        public var pm: String = "PM"

        /// A time by a clock of twelve hours, with `{time}` where the hour and the minute go and `{period}` where the
        /// half of the day does: `{time} {period}`, `2:05 PM`. `time` fills it in.
        public var twelveHourTemplate: String = "{time} {period}"

        /// The phrases that count time, a function for each: "Last 15 minutes", "~ 2 hours ago". The library's own
        /// come with the packs, and write their numbers in `digits`.
        public var timeWords: any PantrixTimeWords {
            get { timeWordsOfAnyLanguage.words.written(in: digits) }
            set { timeWordsOfAnyLanguage = AnyTimeWords(words: newValue) }
        }

        private var timeWordsOfAnyLanguage = AnyTimeWords(words: EnglishTimeWords())

        /// What an elastic date picker's choice of a range by an amount and a unit is called, over it.
        public var quickSelect: String = "Quick select"

        /// What the button that opens an elastic date picker's quick menu is called, to a screen reader.
        public var dateQuickSelect: String = "Date quick select"

        /// The title over the ranges a quick menu offers by name.
        public var commonlyUsed: String = "Commonly used"

        /// The title over the ranges a reader chose lately.
        public var recentlyUsed: String = "Recently used"

        /// The choice of a range that ends now, beside an amount: Last 15 minutes.
        public var lastTime: String = "Last"

        /// The choice of a range that starts now: Next 15 minutes.
        public var nextTime: String = "Next"

        /// What the button that takes the range chosen in an elastic date picker is called.
        public var apply: String = "Apply"

        /// What the button that takes an edit of a range that waits is called.
        public var update: String = "Update"

        /// What the button that reads a range again is called.
        public var refresh: String = "Refresh"

        /// What the button that moves a range back by its own length is called.
        public var previousTimeWindow: String = "Previous time window"

        /// What the button that moves it on by its length is called.
        public var nextTimeWindow: String = "Next time window"

        /// The tab of an end of a range that is a moment on the calendar.
        public var absoluteTime: String = "Absolute"

        /// The tab of an end that is an amount of time from now.
        public var relativeTime: String = "Relative"

        /// The tab of an end that is now.
        public var nowTime: String = "Now"

        /// What the tab of an end that is now says of it.
        public var nowTimeExplained: String =
            "Setting the time to now means that on every refresh this time is set to the time of the refresh."

        /// What the button that makes a range's start now is called.
        public var setStartToNow: String = "Set start date and time to now"

        /// What the button that makes a range's end now is called.
        public var setEndToNow: String = "Set end date and time to now"

        /// What the start of a range is called, on its button and to a screen reader.
        public var startDate: String = "Start date"

        /// What its end is called.
        public var endDate: String = "End date"

        /// What a screen reader is told of an end whose edit waits.
        public var needsUpdating: String = "Needs updating"

        /// What it is told of an end that falls before the start.
        public var invalidDate: String = "Invalid date"

        /// What a press on the button that shows a range by its name does, as a screen reader tells it: the dates take
        /// the name's place.
        public var showDates: String = "Show dates"

        /// A range by its name: the week of now.
        public var thisWeek: String = "This week"

        /// The month of now.
        public var thisMonth: String = "This month"

        /// The year of now.
        public var thisYear: String = "This year"

        /// The day before today.
        public var yesterday: String = "Yesterday"

        /// From the start of the week to now.
        public var weekToDate: String = "Week to date"

        /// From the start of the month to now.
        public var monthToDate: String = "Month to date"

        /// From the start of the year to now.
        public var yearToDate: String = "Year to date"

        /// The name a screen reader hears of the choice between the last and the next amount of time.
        public var timeTense: String = "Time tense"

        /// The name of the field of an amount of time.
        public var timeValue: String = "Time value"

        /// The name of the choice of a unit of time.
        public var timeUnit: String = "Time unit"

        /// What a picker's refresh by itself is called: on the field that sets nothing else.
        public var autoRefresh: String = "Auto refresh"

        /// The switch that turns the refresh by itself on, before its amount and unit.
        public var refreshEvery: String = "Refresh every"

        /// What the line naming the time zone a picker's moments are in starts with.
        public var timeZone: String = "Time zone"

        /// A second written short after a number, where the room is a word's: "5 s".
        public var secondsShort: String = "s"

        /// A minute written short: "5 m".
        public var minutesShort: String = "m"

        /// An hour written short: "5 h".
        public var hoursShort: String = "h"

        /// What a date field's pattern writes a day's two digits as: "DD" in "DD/MM/YYYY", the pattern its box shows
        /// while it is empty and its error names.
        public var dayLetters: String = "DD"

        /// What it writes a month's two digits as.
        public var monthLetters: String = "MM"

        /// What it writes a year's four digits as.
        public var yearLetters: String = "YYYY"

        /// The name of a day's part of a date, as a screen reader is told the order a date field takes them in.
        public var day: String = "Day"

        /// The name of a month's part.
        public var month: String = "Month"

        /// The name of a year's part.
        public var year: String = "Year"

        /// What a date field's button that opens its calendar is called.
        public var openCalendar: String = "Open calendar"

        /// What a date field says of a date that is not written whole, with `{pattern}` where its pattern goes.
        public var dateFormatTemplate: String = "Enter the date as {pattern}"

        /// What it says of a date the calendar has no such day for: the 31st of February.
        public var noSuchDay: String = "There is no such day"

        /// What it says of a day that is there but cannot be chosen.
        public var dayNotAllowed: String = "This day cannot be chosen"

        /// What it says of a day before its first or after its last, with `{start}` and `{end}` where they go.
        public var dateBetweenTemplate: String = "Choose a day from {start} to {end}"

        /// What it says of a day before its first, where it has no last.
        public var dateFromTemplate: String = "Choose {start} or a later day"

        /// What it says of a day after its last, where it has no first.
        public var dateUntilTemplate: String = "Choose {end} or an earlier day"

        /// What a time field's pattern writes an hour's two digits as: "HH" in "HH:MM", the pattern its box shows while
        /// it is empty and its error names.
        public var hourLetters: String = "HH"

        /// What it writes a minute's two digits as.
        public var minuteLetters: String = "MM"

        /// What a time field's button that opens its picker is called.
        public var chooseTime: String = "Choose time"

        /// What a time field says of a time that is not written whole, with `{pattern}` where its pattern goes.
        public var timeFormatTemplate: String = "Enter the time as {pattern}"

        /// What it says of a time the clock has not: 25 o'clock, or a 60th minute.
        public var noSuchTime: String = "There is no such time"

        /// What it says of a time before its first or after its last, with `{start}` and `{end}` where they go.
        public var timeBetweenTemplate: String = "Choose a time from {start} to {end}"

        /// What it says of a time before its first, where it has no last.
        public var timeFromTemplate: String = "Choose {start} or a later time"

        /// What it says of a time after its last, where it has no first.
        public var timeUntilTemplate: String = "Choose {end} or an earlier time"

        /// What the handle between a list and its detail is called, which a keyboard and a screen reader make the list
        /// wider and narrower by.
        public var listWidth: String = "List width"

        /// What the handle between a screen's main content and its supporting pane is called, which a keyboard and a
        /// screen reader make the supporting pane wider and narrower by.
        public var supportingPaneWidth: String = "Supporting pane width"

        /// What the list of what a theme's diagnostics have found is called: a diagnostics inspector's.
        public var diagnostics: String = "Diagnostics"

        /// How many findings the diagnostics have, as the button that opens their list is read out, with `{count}`
        /// where the number goes. `findingCount` fills it in.
        public var findingCountTemplate: String = "Findings: {count}"

        /// What a finding whose view is gone, or that has none, says in place of being shown on the screen.
        public var notOnScreen: String = "Not on screen"

        /// What the button that opens the actions a bar has no room for is called: a page's, a toolbar's or a status
        /// bar's.
        public var moreActions: String = "More actions"

        /// What a text area's counter says once its text is past its limit, with `{count}` where the number of
        /// characters past it goes. `overLimit` fills it in.
        public var overLimitTemplate: String = "{count} over the limit"

        /// What a text area bound to a form's field says is wrong with a text past its limit: the field's error, under
        /// which the counter says how far past it the text is.
        public var tooLong: String = "Too long"

        /// What a code editor's find bar calls putting a text in place of the match that is selected: its button, the
        /// field that holds that text, and the button that shows the field.
        public var replace: String = "Replace"

        /// What the button that puts a text in place of every match of a code editor's search is called.
        public var replaceAll: String = "Replace all"

        /// What the switch of a code editor's search that tells capitals from small letters is called.
        public var matchCase: String = "Match case"

        /// What the switch of a code editor's search that matches only whole words is called.
        public var wholeWord: String = "Whole word"

        /// What the switch of a code editor's search that reads what is looked for as a regular expression is called.
        public var regularExpression: String = "Regular expression"

        /// What the button that goes to the match before the selection is called.
        public var previousMatch: String = "Previous match"

        /// What the button that goes to the match after the selection is called.
        public var nextMatch: String = "Next match"

        /// Which match of a code editor's search is selected, as its find bar writes it, with `{position}` and
        /// `{count}` where they go. `matchPosition` fills it in.
        public var matchPositionTemplate: String = "{position} of {count}"

        /// How many matches a code editor's search found while none is selected, with `{count}` where the number goes.
        /// `matchCount` fills it in.
        public var matchCountTemplate: String = "Matches: {count}"

        /// What a code editor's find bar says of a regular expression that cannot be read.
        public var invalidRegularExpression: String = "Invalid regular expression"

        /// What the key of a code editor's row over a phone's keyboard that indents, as Tab does, is called.
        public var indent: String = "Indent"

        /// What the key of that row that takes the last change back is called.
        public var undo: String = "Undo"

        /// What the key of that row that makes a change taken back again is called.
        public var redo: String = "Redo"

        /// What the key of that row that moves the caret a character to the left is called.
        public var caretLeft: String = "Move left"

        /// What the key of that row that moves the caret a character to the right is called.
        public var caretRight: String = "Move right"

        /// What the key of that row that moves the caret a line up is called.
        public var caretUp: String = "Move up"

        /// What the key of that row that moves the caret a line down is called.
        public var caretDown: String = "Move down"

        /// What a screen reader calls a code editor whose call gives it no name of its own.
        public var codeEditor: String = "Code editor"

        /// What a screen reader says of a code editor that a keyboard writes in, with `{label}` where its name goes:
        /// that Tab indents, and how the keyboard leaves it. `codeEditorKeys` fills it in.
        public var codeEditorKeysTemplate: String = "{label}. Tab indents. Press Escape, then Tab, to leave."

        /// What the handle between two panes is called, which a keyboard and a screen reader make the first pane larger
        /// and smaller by: wider beside the second, taller above it.
        public var paneSize: String = "Pane size"

        /// What the button is called that shows all of what a view holds at once, as large as it fits: a graph's, which
        /// looks at all its cards.
        public var fitToView: String = "Fit to view"

        /// Where an item stands among those beside it, as a screen reader reads it out, with `{position}` and `{count}`
        /// where they go: a graph's card among its siblings. `itemPosition` fills it in.
        public var itemPositionTemplate: String = "{position} of {count}"

        /// What a screen reader calls the bar at the bottom of a window or a pane that says how things stand, a
        /// document's lines and its position, where its caller gives it no name of its own.
        public var statusBar: String = "Status"

        /// What a screen reader is told of a line a comparison's second text took out, with `{line}` where its number
        /// in the first goes. `diffRemoved` fills it in.
        public var diffRemovedTemplate: String = "Removed, line {line}"

        /// What a screen reader is told of a line a comparison's second text put in, with `{line}` where its number
        /// there goes. `diffAdded` fills it in.
        public var diffAddedTemplate: String = "Added, line {line}"

        /// What a comparison's row of folded unchanged lines says, with `{count}` where how many it holds goes.
        /// `diffUnchangedLines` fills it in.
        public var diffUnchangedLinesTemplate: String = "Unchanged lines: {count}"

        /// What a screen reader is told of how many lines a comparison's changes put in and took out, with `{added}`
        /// and `{removed}` where they go. `diffSummary` fills it in.
        public var diffSummaryTemplate: String = "Added: {added}, removed: {removed}"

        /// What a comparison of two texts that are the same says over them.
        public var diffNoChanges: String = "No changes"

        /// What a screen reader calls a change of a comparison, before its place among the changes as it is gone to.
        public var diffChange: String = "Change"

        /// A day written with its month's full name and no day of the week, with `{day}`, `{month}` and `{year}`: a
        /// date a title or a card shows. `fullDate` fills it in.
        public var fullDateTemplate: String = "{month} {day}, {year}"

        /// Two names in a sentence, with `{first}` and `{second}`: `createdAt and eta`. `list` fills it in.
        public var listPairTemplate: String = "{first} and {second}"

        /// What stands between the names of a longer list but the last two: the comma and its space.
        public var listSeparator: String = ", "

        /// The last name of a list of three or more after those before it, with `{rest}` and `{last}`: `a, b, and c`.
        /// `list` fills it in.
        public var listEndTemplate: String = "{rest}, and {last}"

        /// Two names of which one is meant, with `{first}` and `{second}`: `a string or null`. `list` fills it in with
        /// `PantrixListConjunction.or`.
        public var listOrPairTemplate: String = "{first} or {second}"

        /// The last name of a list of three or more of which one is meant, after those before it, with `{rest}` and
        /// `{last}`: `a, b, or c`. `list` fills it in with `PantrixListConjunction.or`.
        public var listOrEndTemplate: String = "{rest}, or {last}"

        /// The names a list does not say, counted, as the last of the list, with `{count}`: `3 more` in `a, b, and 3
        /// more`. `listWithMore(_:more:conjunction:)` fills it in.
        public var othersTemplate: String = "{count} more"

        /// What a screen reader hears of a tab whose document has changes that are not saved, after its label.
        public var unsaved: String = "Unsaved"

        /// What a list that is being searched says while the search the app asked for has not answered yet, and nothing
        /// in it matches: a command palette's.
        public var searching: String = "Searching"

        /// What a field that may stay empty writes at the end of its label, and a screen reader hears after the label's
        /// words.
        public var optional: String = "Optional"

        /// What the button that leaves something without doing it is called: a command palette's over the whole of a
        /// phone's screen, beside its field.
        public var cancel: String = "Cancel"

        /// What stands before a quantity below nought: `-`, and in Arabic one that keeps its place before the digits
        /// where the words around the number run the other way.
        public var minusSign: String = "-"

        /// What something comes to after its name, with `{label}` and `{value}`: what a chart says a place, a slice or
        /// a mark is, and what it writes beside a name in its legend. `named` fills it in.
        public var namedTemplate: String = "{label}: {value}"

        /// The two ends of what goes from one value to another, with `{first}` and `{last}`: a chart's band and a
        /// task's start and end are written so. `valueRange` fills it in.
        public var valueRangeTemplate: String = "{first} – {last}"

        /// What stands between two things a screen reader is told one after the other, each a sentence of its own.
        public var sentenceSeparator: String = ". "

        /// What the space bar is called on a keycap: it is the one key a keyboard writes no name on.
        public var spaceKey: String = "Space"
    }
}

/// The phrases of some language, which can be compared with another's.
private struct AnyTimeWords: Hashable, Sendable {
    let words: any PantrixTimeWords

    static func == (lhs: AnyTimeWords, rhs: AnyTimeWords) -> Bool { AnyHashable(lhs.words) == AnyHashable(rhs.words) }

    func hash(into hasher: inout Hasher) { hasher.combine(AnyHashable(words)) }
}
