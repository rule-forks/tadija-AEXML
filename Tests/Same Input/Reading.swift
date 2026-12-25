import AEXML
import Foundation

enum Reading {
    static func document(_ input: Document) throws -> AEXMLDocument {
        let document = AEXMLDocument(options: input.options)
        do {
            try document.loadXML(input.data)
        } catch {
            throw Refusal(given: [described(document)], error: error)
        }
        return document
    }

    static func tree(_ input: Document) throws -> String {
        try described(document(input))
    }

    static func text(_ input: Document) throws -> String {
        try described(AEXMLDocument(xml: input.text, encoding: input.encoding, options: input.options))
    }

    static func described(_ element: AEXMLElement) -> String {
        let value = element.value.map { $0.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: " ") } ?? "-"
        let attributes = element.attributes.sorted { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
            .map { "\($0.key.debugDescription)=\($0.value.debugDescription)" }
        let error = element.error.map { "\($0)" } ?? "-"
        let parent = element.parent?.name.debugDescription ?? "-"
        return "(\(element.name.debugDescription) \(parent) [\(value)] \(attributes) \(error) \(element.children.map(described).joined()))"
    }

    static func asked(_ input: Document) throws -> String {
        let document = try document(input)
        var found: [String] = [document.root.name, "\(document.root.error.map { "\($0)" } ?? "-")"]
        var elements: [AEXMLElement] = [document.root]
        elements += document.root.allDescendants { _ in true }.prefix(12)
        for element in elements {
            found.append(element.string.debugDescription)
            found.append("\(String(describing: element.bool)) \(String(describing: element.int)) \(String(describing: element.double))")
            let named = element.children.last?.name ?? "none"
            found.append(named + " " + (element[named].error.map { "\($0)" } ?? "found"))
            found.append("\(element.count) \(element.all?.count ?? -1) \(element.first?.string.debugDescription ?? "-") \(element.last?.string.debugDescription ?? "-")")
            found.append("\(element.all(withValue: element.string)?.count ?? -1)")
            found.append("\(element.all(containingAttributeKeys: element.attributes.keys.sorted())?.count ?? -1)")
            found.append("\(element.all(withAttributes: element.attributes)?.count ?? -1)")
            found.append("\(element.hasDescendant { $0.name == element.name }) \(element.firstDescendant { !$0.attributes.isEmpty }?.name ?? "-")")
        }
        return found.joined(separator: "\n")
    }
}
