import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A kind of file a chart is taken out of the app as.
public enum PantrixChartExportFormat: String, Hashable, Sendable, CaseIterable {
    /// A picture of pixels: what every app shows, and no sharper than it was made.
    case png
    /// A picture of lines and shapes, sharp at any size: what a browser and a drawing program open.
    case svg
    /// A page of lines and shapes, sharp at any size: what is printed and put into a report.
    case pdf

    var mimeType: String {
        switch self {
        case .png: "image/png"
        case .svg: "image/svg+xml"
        case .pdf: "application/pdf"
        }
    }
}

/// What lets a reader take a chart out of the app as a file: given to a chart as its `export`, it puts a button among
/// the chart's own, which makes the file and hands it to `onExport`.
///
/// The chart makes the file and does nothing with it: where a file goes is the app's to say. The environment's
/// `pantrixFileSaver` hands it to the reader to keep.
///
/// The file shows the chart as it is on the screen, with what the reader has done to it: the series they have taken out
/// are out, and of a chart that is looked at closer it shows the part in view. The place that is pointed at and its
/// tooltip are not in it, nor are the chart's buttons; the legend stands under the plot.
///
/// ```swift
/// let export = PantrixChartExport(fileName: "revenue") { file in
///     Task { await saver?.save(PantrixFile(name: file.name, data: file.data, mimeType: file.mimeType)) }
/// }
/// PantrixLineChart(data: months, x: { $0.name }, values: revenue, export: export)
/// ```
public struct PantrixChartExport {
    /// The kinds of file the reader chooses from, in the order they are offered. One kind alone is made at the press of
    /// the button, with no choice to make.
    public let formats: [PantrixChartExportFormat]
    /// What the file is called, without the ending its kind adds.
    public let fileName: String
    /// How many pixels a PNG has to each point of the chart. An SVG and a PDF are sharp at any size.
    public let scale: CGFloat
    /// What the file's picture stands on. Nil, the theme's `background`: a chart has no fill of its own. `.clear`
    /// leaves the picture with nothing under it.
    public let background: Color?
    /// The room the picture leaves around the chart on every side, in its `background`.
    public let padding: CGFloat
    /// Handed the file once it is made.
    public let onExport: (PantrixChartExportFile) -> Void

    /// - Parameters:
    ///   - formats: The kinds of file the reader chooses from, in the order they are offered.
    ///   - fileName: What the file is called, without the ending its kind adds.
    ///   - scale: How many pixels a PNG has to each point of the chart.
    ///   - background: What the file's picture stands on, or nil for the theme's `background`.
    ///   - padding: The room the picture leaves around the chart on every side.
    ///   - onExport: Handed the file once it is made.
    public init(
        formats: [PantrixChartExportFormat] = PantrixChartExportFormat.allCases,
        fileName: String = "chart",
        scale: CGFloat = 2,
        background: Color? = nil,
        padding: CGFloat = 12,
        onExport: @escaping (PantrixChartExportFile) -> Void
    ) {
        precondition(!formats.isEmpty, "A chart is exported as one kind of file at the least")
        precondition(scale > 0, "A picture has some pixels to a point: \(scale)")
        precondition(padding >= 0, "The room around a picture is none at the least: \(padding)")
        self.formats = formats
        self.fileName = fileName
        self.scale = scale
        self.background = background
        self.padding = padding
        self.onExport = onExport
    }
}

/// A chart as a file.
public struct PantrixChartExportFile: Hashable, Sendable {
    /// The file's name, with the ending of its kind: `revenue.svg`.
    public let name: String
    /// Its type as the web names types: `image/png`, `image/svg+xml` or `application/pdf`.
    public let mimeType: String
    /// Its kind.
    public let format: PantrixChartExportFormat
    /// What is in it. An SVG is text, in UTF-8.
    public let data: Data

    /// - Parameters:
    ///   - name: The file's name, with the ending of its kind.
    ///   - mimeType: Its type as the web names types.
    ///   - format: Its kind.
    ///   - data: What is in it.
    public init(name: String, mimeType: String, format: PantrixChartExportFormat, data: Data) {
        self.name = name
        self.mimeType = mimeType
        self.format = format
        self.data = data
    }
}
