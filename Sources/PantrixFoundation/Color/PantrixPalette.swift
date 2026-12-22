import SwiftUI

/// The raw colour scales the colour sets are drawn from, each hue in eleven steps.
///
/// A set's roles pick their shades from here. A component reads the roles, `theme.colors.primary`, and never these: a
/// brand changes a role, and a shade is the same in every theme.
public enum PantrixPalette {
    /// Cool grey with a blue cast: the default neutral, and the surfaces, text and lines.
    public static let slate = PantrixColorScale(
        shade50: Color(hex: 0xF8FAFC),
        shade100: Color(hex: 0xF1F5F9),
        shade200: Color(hex: 0xE2E8F0),
        shade300: Color(hex: 0xCBD5E1),
        shade400: Color(hex: 0x94A3B8),
        shade500: Color(hex: 0x64748B),
        shade600: Color(hex: 0x475569),
        shade700: Color(hex: 0x334155),
        shade800: Color(hex: 0x1E293B),
        shade900: Color(hex: 0x0F172A),
        shade950: Color(hex: 0x020617)
    )

    /// Neutral grey with a faint warm cast; no role takes it by default.
    public static let zinc = PantrixColorScale(
        shade50: Color(hex: 0xFAFAFA),
        shade100: Color(hex: 0xF4F4F5),
        shade200: Color(hex: 0xE4E4E7),
        shade300: Color(hex: 0xD4D4D8),
        shade400: Color(hex: 0xA1A1AA),
        shade500: Color(hex: 0x71717A),
        shade600: Color(hex: 0x52525B),
        shade700: Color(hex: 0x3F3F46),
        shade800: Color(hex: 0x27272A),
        shade900: Color(hex: 0x18181B),
        shade950: Color(hex: 0x09090B)
    )

    /// Pure achromatic grey; no role takes it by default.
    public static let neutral = PantrixColorScale(
        shade50: Color(hex: 0xFAFAFA),
        shade100: Color(hex: 0xF5F5F5),
        shade200: Color(hex: 0xE5E5E5),
        shade300: Color(hex: 0xD4D4D4),
        shade400: Color(hex: 0xA3A3A3),
        shade500: Color(hex: 0x737373),
        shade600: Color(hex: 0x525252),
        shade700: Color(hex: 0x404040),
        shade800: Color(hex: 0x262626),
        shade900: Color(hex: 0x171717),
        shade950: Color(hex: 0x0A0A0A)
    )

    /// The default danger.
    public static let red = PantrixColorScale(
        shade50: Color(hex: 0xFEF2F2),
        shade100: Color(hex: 0xFEE2E2),
        shade200: Color(hex: 0xFECACA),
        shade300: Color(hex: 0xFCA5A5),
        shade400: Color(hex: 0xF87171),
        shade500: Color(hex: 0xEF4444),
        shade600: Color(hex: 0xDC2626),
        shade700: Color(hex: 0xB91C1C),
        shade800: Color(hex: 0x991B1B),
        shade900: Color(hex: 0x7F1D1D),
        shade950: Color(hex: 0x450A0A)
    )

    /// Between red and amber: the chart's second colour.
    public static let orange = PantrixColorScale(
        shade50: Color(hex: 0xFFF7ED),
        shade100: Color(hex: 0xFFEDD5),
        shade200: Color(hex: 0xFED7AA),
        shade300: Color(hex: 0xFDBA74),
        shade400: Color(hex: 0xFB923C),
        shade500: Color(hex: 0xF97316),
        shade600: Color(hex: 0xEA580C),
        shade700: Color(hex: 0xC2410C),
        shade800: Color(hex: 0x9A3412),
        shade900: Color(hex: 0x7C2D12),
        shade950: Color(hex: 0x431407)
    )

    /// The default warning.
    public static let amber = PantrixColorScale(
        shade50: Color(hex: 0xFFFBEB),
        shade100: Color(hex: 0xFEF3C7),
        shade200: Color(hex: 0xFDE68A),
        shade300: Color(hex: 0xFCD34D),
        shade400: Color(hex: 0xFBBF24),
        shade500: Color(hex: 0xF59E0B),
        shade600: Color(hex: 0xD97706),
        shade700: Color(hex: 0xB45309),
        shade800: Color(hex: 0x92400E),
        shade900: Color(hex: 0x78350F),
        shade950: Color(hex: 0x451A03)
    )

    /// Lighter than amber. No role and no chart colour takes it by default.
    public static let yellow = PantrixColorScale(
        shade50: Color(hex: 0xFEFCE8),
        shade100: Color(hex: 0xFEF9C3),
        shade200: Color(hex: 0xFEF08A),
        shade300: Color(hex: 0xFDE047),
        shade400: Color(hex: 0xFACC15),
        shade500: Color(hex: 0xEAB308),
        shade600: Color(hex: 0xCA8A04),
        shade700: Color(hex: 0xA16207),
        shade800: Color(hex: 0x854D0E),
        shade900: Color(hex: 0x713F12),
        shade950: Color(hex: 0x422006)
    )

    /// The default success.
    public static let green = PantrixColorScale(
        shade50: Color(hex: 0xF0FDF4),
        shade100: Color(hex: 0xDCFCE7),
        shade200: Color(hex: 0xBBF7D0),
        shade300: Color(hex: 0x86EFAC),
        shade400: Color(hex: 0x4ADE80),
        shade500: Color(hex: 0x22C55E),
        shade600: Color(hex: 0x16A34A),
        shade700: Color(hex: 0x15803D),
        shade800: Color(hex: 0x166534),
        shade900: Color(hex: 0x14532D),
        shade950: Color(hex: 0x052E16)
    )

    /// A green with a blue cast: the chart's third colour.
    public static let emerald = PantrixColorScale(
        shade50: Color(hex: 0xECFDF5),
        shade100: Color(hex: 0xD1FAE5),
        shade200: Color(hex: 0xA7F3D0),
        shade300: Color(hex: 0x6EE7B7),
        shade400: Color(hex: 0x34D399),
        shade500: Color(hex: 0x10B981),
        shade600: Color(hex: 0x059669),
        shade700: Color(hex: 0x047857),
        shade800: Color(hex: 0x065F46),
        shade900: Color(hex: 0x064E3B),
        shade950: Color(hex: 0x022C22)
    )

    /// Between emerald and cyan: a chart colour.
    public static let teal = PantrixColorScale(
        shade50: Color(hex: 0xF0FDFA),
        shade100: Color(hex: 0xCCFBF1),
        shade200: Color(hex: 0x99F6E4),
        shade300: Color(hex: 0x5EEAD4),
        shade400: Color(hex: 0x2DD4BF),
        shade500: Color(hex: 0x14B8A6),
        shade600: Color(hex: 0x0D9488),
        shade700: Color(hex: 0x0F766E),
        shade800: Color(hex: 0x115E59),
        shade900: Color(hex: 0x134E4A),
        shade950: Color(hex: 0x042F2E)
    )

    /// The default info.
    public static let cyan = PantrixColorScale(
        shade50: Color(hex: 0xECFEFF),
        shade100: Color(hex: 0xCFFAFE),
        shade200: Color(hex: 0xA5F3FC),
        shade300: Color(hex: 0x67E8F9),
        shade400: Color(hex: 0x22D3EE),
        shade500: Color(hex: 0x06B6D4),
        shade600: Color(hex: 0x0891B2),
        shade700: Color(hex: 0x0E7490),
        shade800: Color(hex: 0x155E75),
        shade900: Color(hex: 0x164E63),
        shade950: Color(hex: 0x083344)
    )

    /// Between cyan and blue: the chart's last colour.
    public static let sky = PantrixColorScale(
        shade50: Color(hex: 0xF0F9FF),
        shade100: Color(hex: 0xE0F2FE),
        shade200: Color(hex: 0xBAE6FD),
        shade300: Color(hex: 0x7DD3FC),
        shade400: Color(hex: 0x38BDF8),
        shade500: Color(hex: 0x0EA5E9),
        shade600: Color(hex: 0x0284C7),
        shade700: Color(hex: 0x0369A1),
        shade800: Color(hex: 0x075985),
        shade900: Color(hex: 0x0C4A6E),
        shade950: Color(hex: 0x082F49)
    )

    /// The default primary and focus ring.
    public static let blue = PantrixColorScale(
        shade50: Color(hex: 0xEFF6FF),
        shade100: Color(hex: 0xDBEAFE),
        shade200: Color(hex: 0xBFDBFE),
        shade300: Color(hex: 0x93C5FD),
        shade400: Color(hex: 0x60A5FA),
        shade500: Color(hex: 0x3B82F6),
        shade600: Color(hex: 0x2563EB),
        shade700: Color(hex: 0x1D4ED8),
        shade800: Color(hex: 0x1E40AF),
        shade900: Color(hex: 0x1E3A8A),
        shade950: Color(hex: 0x172554)
    )

    /// A deep blue with a violet cast: a chart colour.
    public static let indigo = PantrixColorScale(
        shade50: Color(hex: 0xEEF2FF),
        shade100: Color(hex: 0xE0E7FF),
        shade200: Color(hex: 0xC7D2FE),
        shade300: Color(hex: 0xA5B4FC),
        shade400: Color(hex: 0x818CF8),
        shade500: Color(hex: 0x6366F1),
        shade600: Color(hex: 0x4F46E5),
        shade700: Color(hex: 0x4338CA),
        shade800: Color(hex: 0x3730A3),
        shade900: Color(hex: 0x312E81),
        shade950: Color(hex: 0x1E1B4B)
    )

    /// A blue purple. No role and no chart colour takes it by default.
    public static let violet = PantrixColorScale(
        shade50: Color(hex: 0xF5F3FF),
        shade100: Color(hex: 0xEDE9FE),
        shade200: Color(hex: 0xDDD6FE),
        shade300: Color(hex: 0xC4B5FD),
        shade400: Color(hex: 0xA78BFA),
        shade500: Color(hex: 0x8B5CF6),
        shade600: Color(hex: 0x7C3AED),
        shade700: Color(hex: 0x6D28D9),
        shade800: Color(hex: 0x5B21B6),
        shade900: Color(hex: 0x4C1D95),
        shade950: Color(hex: 0x2E1065)
    )

    /// Between violet and pink. No role and no chart colour takes it by default.
    public static let purple = PantrixColorScale(
        shade50: Color(hex: 0xFAF5FF),
        shade100: Color(hex: 0xF3E8FF),
        shade200: Color(hex: 0xE9D5FF),
        shade300: Color(hex: 0xD8B4FE),
        shade400: Color(hex: 0xC084FC),
        shade500: Color(hex: 0xA855F7),
        shade600: Color(hex: 0x9333EA),
        shade700: Color(hex: 0x7E22CE),
        shade800: Color(hex: 0x6B21A8),
        shade900: Color(hex: 0x581C87),
        shade950: Color(hex: 0x3B0764)
    )

    /// A chart colour.
    public static let pink = PantrixColorScale(
        shade50: Color(hex: 0xFDF2F8),
        shade100: Color(hex: 0xFCE7F3),
        shade200: Color(hex: 0xFBCFE8),
        shade300: Color(hex: 0xF9A8D4),
        shade400: Color(hex: 0xF472B6),
        shade500: Color(hex: 0xEC4899),
        shade600: Color(hex: 0xDB2777),
        shade700: Color(hex: 0xBE185D),
        shade800: Color(hex: 0x9D174D),
        shade900: Color(hex: 0x831843),
        shade950: Color(hex: 0x500724)
    )

    /// A pink red: a chart colour.
    public static let rose = PantrixColorScale(
        shade50: Color(hex: 0xFFF1F2),
        shade100: Color(hex: 0xFFE4E6),
        shade200: Color(hex: 0xFECDD3),
        shade300: Color(hex: 0xFDA4AF),
        shade400: Color(hex: 0xFB7185),
        shade500: Color(hex: 0xF43F5E),
        shade600: Color(hex: 0xE11D48),
        shade700: Color(hex: 0xBE123C),
        shade800: Color(hex: 0x9F1239),
        shade900: Color(hex: 0x881337),
        shade950: Color(hex: 0x4C0519)
    )

    /// Every scale by its name, for a catalogue of colours.
    public static let all: KeyValuePairs<String, PantrixColorScale> = [
        "slate": slate,
        "zinc": zinc,
        "neutral": neutral,
        "red": red,
        "orange": orange,
        "amber": amber,
        "yellow": yellow,
        "green": green,
        "emerald": emerald,
        "teal": teal,
        "cyan": cyan,
        "sky": sky,
        "blue": blue,
        "indigo": indigo,
        "violet": violet,
        "purple": purple,
        "pink": pink,
        "rose": rose
    ]
}
