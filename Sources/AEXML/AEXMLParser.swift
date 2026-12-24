/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

import Foundation
import W3C_XML

#if canImport(FoundationXML)
    import FoundationXML
#endif

internal class AEXMLParser: NSObject, XMLParserDelegate {

    let document: AEXMLDocument
    let data: Data

    var currentParent: AEXMLElement?
    var currentElement: AEXMLElement?
    var currentValue = String()

    var parseError: (any Swift.Error)?

    init(document: AEXMLDocument, data: Data) {
        self.document = document
        self.data = data
        currentParent = document

        super.init()
    }
}

extension AEXMLParser {

    private var parserSettings: AEXMLOptions.ParserSettings { document.options.parserSettings }

    func parse() throws {
        guard !data.isEmpty else { throw AEXMLError.parsingFailed }

        if !parserSettings.shouldProcessNamespaces, !parserSettings.shouldReportNamespacePrefixes,
            !parserSettings.shouldResolveExternalEntities, let root = W3C.XML.Element(root: data)
        {
            read(root)
            return
        }

        let parser = XMLParser(data: data)
        #if canImport(FoundationXML)
            parser.delegate = self
        #else
            unsafe parser.delegate = self
        #endif

        parser.shouldProcessNamespaces = parserSettings.shouldProcessNamespaces
        parser.shouldReportNamespacePrefixes = parserSettings.shouldReportNamespacePrefixes
        parser.shouldResolveExternalEntities = parserSettings.shouldResolveExternalEntities

        let success = parser.parse()

        if !success {
            guard let error = parseError else { throw AEXMLError.parsingFailed }
            throw error
        }
    }

    private func read(_ element: W3C.XML.Element) {
        start(element.name.qualified, attributes: element.reported)
        for content in element.content {
            switch content {
            case .element(let child): read(child)
            case .text(let text): characters(text)
            case .cdata, .comment, .instruction: break
            }
        }
        end()
    }

    private func start(_ name: String, attributes: [String: String]) {
        currentValue = String()
        currentElement = currentParent?.addChild(name: name, attributes: attributes)
        currentParent = currentElement
    }

    private func characters(_ string: String) {
        currentValue.append(string)
        currentElement?.value = currentValue.isEmpty ? nil : currentValue
    }

    private func end() {
        if parserSettings.shouldTrimWhitespace {
            currentParent?.value = currentParent?.value?
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        currentParent = currentParent?.parent
        currentElement = nil
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String]
    ) {
        start(elementName, attributes: attributeDict)
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        characters(string)
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        end()
    }

    func parser(_ parser: XMLParser, parseErrorOccurred parseError: any Swift.Error) {
        self.parseError = parseError
    }
}
