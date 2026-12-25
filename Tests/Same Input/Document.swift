import AEXML
import Foundation

struct Document {
    var options: AEXMLOptions
    var text: String
    var written: String
    let encoding: String.Encoding
    let marked: Bool
    var damage: [(place: UInt64, byte: UInt8)] = []
    let choices: UInt64
    var built = Writing.pieces

    var data: Data {
        var bytes = [UInt8](written.data(using: encoding, allowLossyConversion: true) ?? Data(written.utf8))
        if marked { bytes = Self.mark(encoding) + bytes }
        for (place, byte) in damage where !bytes.isEmpty { bytes[Int(place % UInt64(bytes.count))] = byte }
        return Data(bytes)
    }

    var shown: String {
        let settings = options.parserSettings
        let flags = [
            settings.shouldProcessNamespaces ? "namespaces" : nil,
            settings.shouldReportNamespacePrefixes ? "prefixes" : nil,
            settings.shouldResolveExternalEntities ? "external entities" : nil,
            settings.shouldTrimWhitespace ? "trimmed" : nil,
        ].compactMap { $0 }
        let start = String(decoding: data.prefix(2000), as: UTF8.self).debugDescription
        return "\(data.count) bytes \(flags) \(options.documentHeader.xmlString) \(start)"
    }

    var keepingWhitespace: Document {
        var document = self
        document.options.parserSettings.shouldTrimWhitespace = false
        return document
    }

    init(_ random: inout Random) {
        choices = random.next()
        options = Self.options(&random)
        let declared = random.pick(Self.encodings)
        encoding = declared.encoding
        var writer = Writer(random: random)
        text = writer.document(declaring: random.chance(60) ? declared.name : nil)
        random = writer.random
        marked = declared.marked
        written = text
        if random.chance(25) {
            for _ in 0..<random.pick([1, 1, 1, 2, 3]) { written = Self.altered(written, &random) }
        }
        if random.chance(4) {
            for _ in 0..<random.number(1...3) {
                let place = random.next()
                damage.append((place, random.pick([0, 0x80, 0xBF, 0xC0, 0xED, 0xF5, 0xFF, UInt8(random.number(0...255))])))
            }
        }
    }

    static let causes: [(name: String, without: (Document) -> Document)] = [
        ("an instruction with no data", { $0.replacing("<\\?([^\\s?<>/]+)[ \\t\\r\\n]*\\?>", "<?$1 q?>") }),
        ("a notation declaration", { $0.replacing("<!NOTATION[^>]*>", "") }),
        ("an attribute list declaration", { $0.replacing("<!ATTLIST[^>]*>", "") }),
        ("a reference to an undeclared parameter entity", { $0.replacing("%p;", "") }),
        ("a line break after a name with a colon", { $0.replacing("([<\\s][^\\s<>/=]*:[^\\s<>/=]*)\\r\\n", "$1\n") }),
        ("a zero width no-break space", { $0.replacing("\\x{FEFF}", "") }),
    ]

    private func replacing(_ pattern: String, _ other: String) -> Document {
        var document = self
        document.text = text.replacingOccurrences(of: pattern, with: other, options: .regularExpression)
        document.written = written.replacingOccurrences(of: pattern, with: other, options: .regularExpression)
        document.built = built.map { $0.replacingOccurrences(of: pattern, with: other, options: .regularExpression) }
        return document
    }

    static let encodings: [(name: String, encoding: String.Encoding, marked: Bool)] = [
        ("utf-8", .utf8, false), ("utf-8", .utf8, false), ("utf-8", .utf8, false), ("utf-8", .utf8, false),
        ("utf-8", .utf8, false), ("utf-8", .utf8, false), ("UTF-8", .utf8, true), ("utf-16", .utf16LittleEndian, true),
        ("UTF-16", .utf16BigEndian, true), ("utf-16", .utf16LittleEndian, false), ("utf-32", .utf32LittleEndian, true),
        ("iso-8859-1", .isoLatin1, false), ("windows-1252", .windowsCP1252, false), ("us-ascii", .utf8, false),
        ("utf-16", .utf8, false), ("utf-8", .isoLatin1, false), ("x-unknown", .utf8, false),
    ]

    static func mark(_ encoding: String.Encoding) -> [UInt8] {
        switch encoding {
        case .utf8: [0xEF, 0xBB, 0xBF]
        case .utf16LittleEndian: [0xFF, 0xFE]
        case .utf16BigEndian: [0xFE, 0xFF]
        case .utf32LittleEndian: [0xFF, 0xFE, 0, 0]
        default: []
        }
    }

    static func options(_ random: inout Random) -> AEXMLOptions {
        var options = AEXMLOptions()
        options.parserSettings.shouldProcessNamespaces = random.chance(8)
        options.parserSettings.shouldReportNamespacePrefixes = random.chance(8)
        options.parserSettings.shouldResolveExternalEntities = random.chance(8)
        options.parserSettings.shouldTrimWhitespace = random.chance(70)
        if random.chance(30) { options.documentHeader.version = random.pick([1.0, 1.1, 2, 0, 1.25]) }
        if random.chance(30) { options.documentHeader.encoding = random.pick(["utf-8", "utf-16", "iso-8859-1", "", "a\"b<"]) }
        if random.chance(30) { options.documentHeader.standalone = random.pick(["yes", "no", "", "maybe"]) }
        return options
    }

    static let pieces = [
        "<", ">", "/", "&", ";", "\"", "'", "=", " ", "\n", "\r", "\t", "a", "é", ":", "?", "!", "-", "--", "]]>", "<![CDATA[",
        "<!--", "-->", "<?", "?>", "<!DOCTYPE a>", "&lt;", "&#", "&#x0;", "&#xD800;", "&u;", "</a>", "<a>", "<a/>", " xmlns:p='u'",
        "xmlns=''", "\u{0}", "\u{1}", "\u{B}", "\u{7F}", "\u{85}", "\u{A0}", "\u{2028}", "\u{FEFF}", "\u{FFFE}", "\u{1F600}",
    ]

    static func altered(_ text: String, _ random: inout Random) -> String {
        var scalars = Array(text.unicodeScalars)
        let place = random.number(0...scalars.count)
        switch random.number(0...4) {
        case 0, 1: scalars.insert(contentsOf: Array(random.pick(pieces).unicodeScalars), at: place)
        case 2: scalars.removeSubrange(place..<min(scalars.count, place + random.number(1...4)))
        case 3: scalars.removeSubrange(place...)
        default:
            let end = min(scalars.count, place + random.number(1...12))
            let moved = Array(scalars[place..<end])
            scalars.insert(contentsOf: moved, at: random.number(0...scalars.count))
        }
        var altered = String.UnicodeScalarView()
        altered.append(contentsOf: scalars)
        return String(altered)
    }
}
