/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

import Foundation

open class AEXMLElement {

    open internal(set) weak var parent: AEXMLElement?

    open internal(set) var children = [AEXMLElement]()

    open var name: String

    open var value: String?

    open var attributes: [String: String]

    open var error: AEXMLError?

    open var string: String { return value ?? String() }

    open var bool: Bool? {
        switch string.lowercased() {
        case "true", "1":
            return true

        case "false", "0":
            return false

        default:
            return nil
        }
    }

    open var int: Int? { return Int(string) }

    open var double: Double? { return Double(string) }

    public init(name: String, value: String? = nil, attributes: [String: String] = [:]) {
        self.name = name
        self.value = value
        self.attributes = attributes
    }

    open subscript(key: String) -> AEXMLElement {
        guard
            let
                first = children.first(where: { $0.name == key })
        else {
            let errorElement = AEXMLElement(name: key)
            errorElement.error = AEXMLError.elementNotFound
            return errorElement
        }
        return first
    }

    open var all: [AEXMLElement]? { return parent?.children.filter { $0.name == self.name } }

    open var first: AEXMLElement? { return all?.first }

    open var last: AEXMLElement? { return all?.last }

    open var count: Int { return all?.count ?? 0 }

    open func all(withValue value: String) -> [AEXMLElement]? {
        return all?.compactMap {
            $0.value == value ? $0 : nil
        }
    }

    open func all(containingAttributeKeys keys: [String]) -> [AEXMLElement]? {
        return all?.compactMap { element in
            keys.reduce(true) { result, key in
                result && Array(element.attributes.keys).contains(key)
            } ? element : nil
        }
    }

    open func all(withAttributes attributes: [String: String]) -> [AEXMLElement]? {
        let keys = Array(attributes.keys)
        return all(containingAttributeKeys: keys)?.compactMap { element in
            attributes.reduce(true) { result, attribute in
                result && element.attributes[attribute.key] == attribute.value
            } ? element : nil
        }
    }

    open func allDescendants(where predicate: (AEXMLElement) -> Bool) -> [AEXMLElement] {
        var result: [AEXMLElement] = []

        for child in children {
            if predicate(child) {
                result.append(child)
            }
            result.append(contentsOf: child.allDescendants(where: predicate))
        }

        return result
    }

    open func firstDescendant(where predicate: (AEXMLElement) -> Bool) -> AEXMLElement? {
        for child in children {
            if predicate(child) {
                return child
            } else if let descendant = child.firstDescendant(where: predicate) {
                return descendant
            }
        }
        return nil
    }

    open func hasDescendant(where predicate: (AEXMLElement) -> Bool) -> Bool {
        return firstDescendant(where: predicate) != nil
    }

    @discardableResult
    open func addChild(_ child: AEXMLElement) -> AEXMLElement {
        child.parent = self
        children.append(child)
        return child
    }

    @discardableResult
    open func addChild(
        name: String,
        value: String? = nil,
        attributes: [String: String] = [:]
    ) -> AEXMLElement {
        let child = AEXMLElement(name: name, value: value, attributes: attributes)
        return addChild(child)
    }

    @discardableResult
    open func addChildren(_ children: [AEXMLElement]) -> [AEXMLElement] {
        children.forEach { addChild($0) }
        return children
    }

    open func removeFromParent() {
        if let index = parent?.children.firstIndex(where: { $0 === self }) {
            parent?.children.remove(at: index)
        }
    }

    open var xml: String {
        var xml = String()

        xml += indent(withDepth: parentsCount - 1)
        xml += "<\(name)"

        if attributes.count > 0 {
            for (key, value) in attributes.sorted(by: { $0.key < $1.key }) {
                xml += " \(key)=\"\(value.xmlEscaped)\""
            }
        }

        if value == nil && children.count == 0 {
            xml += " />"
        } else {
            if children.count > 0 {
                xml += ">\n"
                for child in children {
                    xml += "\(child.xml)\n"
                }
                xml += indent(withDepth: parentsCount - 1)
                xml += "</\(name)>"
            } else {
                xml += ">\(string.xmlEscaped)</\(name)>"
            }
        }

        return xml
    }

    open var xmlCompact: String {
        let chars = CharacterSet(charactersIn: "\n\t")
        return xml.components(separatedBy: chars).joined()
    }

    open var xmlSpaces: String {
        let chars = CharacterSet(charactersIn: "\t")
        return xml.components(separatedBy: chars).joined(separator: "    ")
    }

    open var xmlDoubleSpace: String {
        let chars = CharacterSet(charactersIn: "\t")
        return xml.components(separatedBy: chars).joined(separator: "  ")
    }

    private var parentsCount: Int {
        var count = 0
        var element = self

        while let parent = element.parent {
            count += 1
            element = parent
        }

        return count
    }

    private func indent(withDepth depth: Int) -> String {
        var count = depth
        var indent = String()

        while count > 0 {
            indent += "\t"
            count -= 1
        }

        return indent
    }

}

extension String {

    public var xmlEscaped: String {
        var escaped = replacingOccurrences(of: "&", with: "&amp;", options: .literal)

        let escapeChars = ["<": "&lt;", ">": "&gt;", "'": "&apos;", "\"": "&quot;", "\n": "&#10;", "\r": "&#13;", "\t": "&#9;"]
        for (char, echar) in escapeChars {
            escaped = escaped.replacingOccurrences(of: char, with: echar, options: .literal)
        }

        return escaped
    }

}
