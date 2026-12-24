/**
 *  https://github.com/tadija/AEXML
 *  Copyright © Marko Tadić 2014-2026
 *  Licensed under the MIT license
 */

public struct AEXMLOptions: Sendable {

    public struct DocumentHeader: Sendable {
        public var version = 1.0

        public var encoding = "utf-8"

        public var standalone = "no"

        public var xmlString: String {
            return "<?xml version=\"\(version)\" encoding=\"\(encoding)\" standalone=\"\(standalone)\"?>"
        }
    }

    public struct ParserSettings: Sendable {
        public var shouldProcessNamespaces = false

        public var shouldReportNamespacePrefixes = false

        public var shouldResolveExternalEntities = false

        public var shouldTrimWhitespace = true
    }

    public var documentHeader = DocumentHeader()

    public var parserSettings = ParserSettings()

    public init() {}

}
