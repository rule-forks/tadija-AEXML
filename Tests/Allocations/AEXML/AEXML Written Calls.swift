#if (os(macOS) || os(Linux)) && !DEBUG
    import AEXML
    import Benchmark
    import Foundation
    import Testing

    // The generated calls share one element between all of them, and `addChild(_:)` and the builders make it its own
    // parent, so writing it never ends. Each call here has values of its own, built outside the count.
    extension Allocations {
        private nonisolated(unsafe) static let written = AEXMLElement(name: "a", value: "b", attributes: ["c": "d"])

        private static let bytes = Data("<a c=\"d\">b</a>".utf8)

        private static let text = "<a c=\"d\">b</a>"

        private nonisolated(unsafe) static let loaded = AEXMLDocument()

        private static let header = AEXMLOptions().documentHeader

        @Test
        func `writing an element`() {
            Self.record("AEXMLElement.xml", expected: 1) { Benchmark.consume(Self.written.xml) }
            Self.record("AEXMLElement.xmlCompact", expected: 1) { Benchmark.consume(Self.written.xmlCompact) }
            Self.record("AEXMLElement.xmlSpaces", expected: 1) { Benchmark.consume(Self.written.xmlSpaces) }
            Self.record("AEXMLElement.xmlDoubleSpace", expected: 1) { Benchmark.consume(Self.written.xmlDoubleSpace) }
            Self.record("AEXMLOptions.DocumentHeader.xmlString", expected: 1) { Benchmark.consume(Self.header.xmlString) }
        }

        @Test
        func `reading a document`() {
            Self.record("AEXMLDocument.init(xml:options:)", expected: 1) {
                Benchmark.consume(try? AEXMLDocument(xml: Self.bytes))
            }
            Self.record("AEXMLDocument.init(xml:encoding:options:)", expected: 1) {
                Benchmark.consume(try? AEXMLDocument(xml: Self.text, encoding: .utf8))
            }
            Self.record("AEXMLDocument.loadXML(_:)", expected: 1) {
                Benchmark.consume(try? Self.loaded.loadXML(Self.bytes))
            }
        }
    }
#endif
