/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

public import Foundation

open class AEXMLDocument: AEXMLElement {

    open var root: AEXMLElement {
        guard let rootElement = children.first else {
            let errorElement = AEXMLElement(name: "Error")
            errorElement.error = AEXMLError.rootElementMissing
            return errorElement
        }
        return rootElement
    }

    public let options: AEXMLOptions

    public init(root: AEXMLElement? = nil, options: AEXMLOptions = AEXMLOptions()) {
        self.options = options

        let documentName = String(describing: AEXMLDocument.self)
        super.init(name: documentName)

        parent = nil

        if let rootElement = root {
            addChild(rootElement)
        }
    }

    public convenience init(xml: Data, options: AEXMLOptions = AEXMLOptions()) throws {
        self.init(options: options)
        try loadXML(xml)
    }

    public convenience init(
        xml: String,
        encoding: String.Encoding = String.Encoding.utf8,
        options: AEXMLOptions = AEXMLOptions()
    ) throws {
        guard let data = xml.data(using: encoding) else { throw AEXMLError.parsingFailed }
        try self.init(xml: data, options: options)
    }

    open func loadXML(_ data: Data) throws {
        children.removeAll(keepingCapacity: false)
        let xmlParser = AEXMLParser(document: self, data: data)
        try xmlParser.parse()
    }

    override open var xml: String {
        var xml = "\(options.documentHeader.xmlString)\n"
        xml += root.xml
        return xml
    }

}
