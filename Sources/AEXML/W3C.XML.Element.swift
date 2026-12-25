import Foundation
import W3C_XML

extension W3C.XML.Element {

    init?(root data: Data) {
        guard data.count <= 10_000_000, let document = try? W3C.XML.Document(data, depth: 256),
            document.doctype?.internalSubset.map(Self.isLeftToFoundation) != true,
            document.root.isPlain
        else { return nil }
        self = document.root
    }

    private static let reserved = ["http://www.w3.org/XML/1998/namespace", "http://www.w3.org/2000/xmlns/"]

    private static func isLeftToFoundation(_ subset: String) -> Bool {
        if subset.contains("<!ENTITY") { return true }
        if subset.contains("<!ATTLIST") || subset.contains("<!NOTATION") { return false }
        return !subset.allSatisfy(\.isWhitespace)
    }

    private var isPlain: Bool {
        namespaces.allSatisfy { namespace in
            guard let uri = namespace.uri else { return namespace.prefix == nil }
            return namespace.prefix != "xml" && namespace.prefix != "xmlns" && !Self.reserved.contains(uri.value)
        }
            && content.allSatisfy { content in
                switch content {
                case .element(let child): child.isPlain
                case .cdata: false
                case .text, .comment, .instruction: true
                }
            }
    }

    var reported: [String: String] {
        var reported: [String: String] = [:]
        for attribute in attributes { reported[attribute.name.qualified] = attribute.value }
        for namespace in namespaces {
            reported[namespace.prefix.map { "xmlns:\($0)" } ?? "xmlns"] = namespace.uri?.value ?? ""
        }
        return reported
    }
}
