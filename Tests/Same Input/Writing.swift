import AEXML
import Foundation

enum Writing {
    static func again(_ input: Document) throws -> String {
        let document = try Reading.document(input)
        var written = [document.xml, document.xmlCompact]
        if input.data.count < 100_000 { written += [document.xmlSpaces, document.xmlDoubleSpace, document.root.xml] }
        let read = AEXMLDocument(options: input.options)
        do {
            try read.loadXML(Data(document.xml.utf8))
        } catch {
            throw Refusal(given: written, error: error)
        }
        return (written + [Reading.described(read)]).joined(separator: "\n---\n")
    }

    static func built(_ input: Document) throws -> String {
        var random = Random(seed: input.choices)
        let document = AEXMLDocument(options: input.options)
        let root = document.addChild(element(&random, input.built, depth: 0))
        if random.chance(20) { root.addChildren([element(&random, input.built, depth: 2), element(&random, input.built, depth: 2)]) }
        if random.chance(20) { root.children.first?.removeFromParent() }
        if random.chance(10) { root.value = text(&random, input.built) }
        let written = [document.xml, document.xmlCompact, Reading.described(document)]
        let read = AEXMLDocument(options: input.options)
        do {
            try read.loadXML(Data(document.xml.utf8))
        } catch {
            throw Refusal(given: written, error: error)
        }
        return (written + [Reading.described(read)]).joined(separator: "\n---\n")
    }

    static func element(_ random: inout Random, _ pieces: [String], depth: Int) -> AEXMLElement {
        var attributes: [String: String] = [:]
        while random.chance(30) { attributes[random.pick(["a", "b", "id", "é", "p:a", "xml:lang"])] = text(&random, pieces) }
        let element = AEXMLElement(
            name: random.pick(["a", "b", "item", "é", "p:a", "a-b"]),
            value: random.chance(50) ? text(&random, pieces) : nil,
            attributes: attributes
        )
        if depth < 3 {
            while random.chance(30) { element.addChild(Writing.element(&random, pieces, depth: depth + 1)) }
        }
        return element
    }

    static let pieces = [
        "x", " ", "&", "<", ">", "'", "\"", "\n", "\r", "\t", "]]>", "&amp;", "é", "\u{85}", "\u{2028}", "\u{FEFF}", "\u{1F600}", "\u{1}", "<!--", "%",
        "\\",
    ]

    static func text(_ random: inout Random, _ pieces: [String]) -> String {
        (0..<random.number(0...4)).map { _ in random.pick(pieces) }.joined()
    }
}
