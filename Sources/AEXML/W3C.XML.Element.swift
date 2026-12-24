import Foundation
import W3C_XML

extension W3C.XML.Element {

    init?(root data: Data) {
        guard data.count <= 10_000_000, let document = try? W3C.XML.Document(data, depth: 256),
            document.doctype?.internalSubset?.contains("<!ENTITY") != true,
            document.root.isPlain
        else { return nil }
        self = document.root
    }

    private var isPlain: Bool {
        namespaces.allSatisfy { $0.prefix == nil || $0.uri != nil && $0.prefix != "xml" && $0.prefix != "xmlns" }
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
