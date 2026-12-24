#if DEBUG
    import PantrixComponents
    import PantrixFoundation

    /// A half year of visits, for the previews.
    struct SampleMonth {
        let name: String
        let desktop: Double
        let mobile: Double

        static let all = [
            ("Jan", 186, 80), ("Feb", 305, 200), ("Mar", 237, 120), ("Apr", 73, 190), ("May", 209, 130),
            ("Jun", 264, 140)
        ].map { SampleMonth(name: $0, desktop: $1, mobile: $2) }

        static var both: [PantrixChartValue<SampleMonth>] {
            [
                PantrixChartValue("desktop", "Desktop") { $0.desktop },
                PantrixChartValue("mobile", "Mobile") { $0.mobile }
            ]
        }
    }
#endif
