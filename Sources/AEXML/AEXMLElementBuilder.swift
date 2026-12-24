/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

@resultBuilder
public enum AEXMLElementBuilder {

    public static func buildBlock(_ components: AEXMLElement...) -> [AEXMLElement] {
        components
    }

    public static func buildOptional(_ component: [AEXMLElement]?) -> [AEXMLElement] {
        component ?? []
    }

    public static func buildEither(first component: [AEXMLElement]) -> [AEXMLElement] {
        component
    }

    public static func buildEither(second component: [AEXMLElement]) -> [AEXMLElement] {
        component
    }

    public static func buildArray(_ components: [[AEXMLElement]]) -> [AEXMLElement] {
        components.flatMap { $0 }
    }

    public static func buildLimitedAvailability(_ component: [AEXMLElement]) -> [AEXMLElement] {
        component
    }

    public static func buildExpression(_ expression: AEXMLElement) -> [AEXMLElement] {
        [expression]
    }

    public static func buildExpression(_ expression: [AEXMLElement]) -> [AEXMLElement] {
        expression
    }

    public static func buildExpression(_ expression: [[AEXMLElement]]) -> [AEXMLElement] {
        expression.flatMap { $0 }
    }

    public static func buildPartialBlock(first: [AEXMLElement]) -> [AEXMLElement] {
        first
    }

    public static func buildPartialBlock(accumulated: [AEXMLElement], next: [AEXMLElement]) -> [AEXMLElement] {
        accumulated + next
    }

}
