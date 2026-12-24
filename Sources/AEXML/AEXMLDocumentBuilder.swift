/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

@resultBuilder
public enum AEXMLDocumentBuilder {

    public static func buildBlock(_ component: AEXMLElement) -> AEXMLDocument {
        AEXMLDocument(root: component)
    }

    public static func buildOptional(_ component: AEXMLElement?) -> AEXMLDocument {
        AEXMLDocument(root: component)
    }

    public static func buildEither(first component: AEXMLElement) -> AEXMLDocument {
        AEXMLDocument(root: component)
    }

    public static func buildEither(second component: AEXMLElement) -> AEXMLDocument {
        AEXMLDocument(root: component)
    }

}

extension AEXMLDocument {

    public convenience init(
        options: AEXMLOptions = AEXMLOptions(),
        @AEXMLDocumentBuilder rootBuilder: () -> AEXMLElement
    ) {
        self.init(
            root: rootBuilder(),
            options: options
        )
    }

}

extension AEXMLElement {

    public convenience init(
        _ name: String,
        attributes: [String: String] = [:],
        @AEXMLElementBuilder childrenBuilder: () -> [AEXMLElement]
    ) {
        self.init(
            name: name,
            attributes: attributes
        )

        addChildren(childrenBuilder())
    }

}
