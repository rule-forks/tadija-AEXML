import AEXML
import Foundation
import Testing

#if canImport(FoundationXML)
import FoundationXML
#endif

@Suite struct `Document Reading` {

    private static func shown(_ name: String, _ value: String?, _ attributes: [String: String], _ children: String) -> String {
        let attributes = attributes.sorted { $0.key < $1.key }.map { "\($0.key)=\(Array($0.value.unicodeScalars))" }
        return "(\(name) \(value.map { "\(Array($0.unicodeScalars))" } ?? "nil") \(attributes) \(children))"
    }

    private static func shown(_ element: AEXMLElement) -> String {
        shown(element.name, element.value, element.attributes, element.children.map { shown($0) }.joined())
    }

    private static func read(_ data: Data) -> String {
        var options = AEXMLOptions()
        options.parserSettings.shouldTrimWhitespace = false
        let document = AEXMLDocument(options: options)
        var failure = ""
        do {
            try document.loadXML(data)
        } catch {
            failure = "\((error as NSError).domain) \((error as NSError).code)"
        }
        return document.children.map { shown($0) }.joined() + failure
    }

    /// The events of Foundation's parser, put together as AEXML 4.8.0 does.
    private final class Reference: NSObject, XMLParserDelegate {
        struct Element {
            var name: String
            var attributes: [String: String]
            var value: String?
            var children = ""
        }
        var open = [Element(name: "", attributes: [:])]
        var text = ""
        var isBeforeChild = false
        var failure = ""

        func parser(
            _ parser: XMLParser,
            didStartElement name: String,
            namespaceURI: String?,
            qualifiedName: String?,
            attributes: [String: String]
        ) {
            text = ""
            isBeforeChild = true
            open.append(Element(name: name, attributes: attributes))
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            text += string
            if isBeforeChild { open[open.count - 1].value = text }
        }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            close()
        }

        func parser(_ parser: XMLParser, parseErrorOccurred error: any Error) {
            failure = "\((error as NSError).domain) \((error as NSError).code)"
        }

        func close() {
            isBeforeChild = false
            let element = open.removeLast()
            open[open.count - 1].children += shown(element.name, element.value, element.attributes, element.children)
        }
    }

    private static func reference(_ data: Data) -> String {
        let reference = Reference()
        let parser = XMLParser(data: data)
        parser.delegate = reference
        let isRead = parser.parse()
        while reference.open.count > 1 { reference.close() }
        guard !isRead else { return reference.open[0].children }
        // Foundation on macOS fails without an error for some documents; AEXML 4.8.0 then throws its own.
        let unreported = AEXMLError.parsingFailed as NSError
        return reference.open[0].children
            + (reference.failure.isEmpty ? "\(unreported.domain) \(unreported.code)" : reference.failure)
    }

    @Test(arguments: [
        "<a/>", "<a></a>", "<a>  </a>", "<a>x<!--c-->z</a>", "<a>x<?p q?>z</a>", " <a>1<b>2</b>3<c>4</c>5</a>",
        "<a b='&lt;&#65;&#10;'>&amp;&#x41;&lt;</a>", "<a b='1\r\n2\t3'>x\r\ny\rz</a>", "<a>\u{A0}x\u{2028}\u{200B}</a>",
        "<a>e\u{301}\u{1F600}</a>", "\u{FEFF}<a>x</a>", "<a xml:space='preserve' xml:lang='en'> x </a>",
        "<?xml version='1.0' encoding='utf-8' standalone='yes'?>\n<a/>\n<!--x-->\n", "<a>x<![CDATA[<y>]]>z</a>",
        "<a><![CDATA[ y ]]></a>", "<é ü='ß'/>",
    ])
    func `a document reads as Foundation reads it`(_ text: String) {
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
    }

    @Test(arguments: [
        "<p:a xmlns:p='u:x' xmlns='d' p:z='1' q='2'><b/></p:a>", "<p:a q:z='1'/>", "<a xmlns='a b'/>", "<a xmlns=''/>",
        "<a xmlns:p='u' xmlns:q='u' p:x='1' q:x='2'/>", "<a:b:c/>", "<:a/>", "<a xmlns:p=''/>", "<a xmlns:xml='foo'/>",
        "<a xmlns:xml='http://www.w3.org/XML/1998/namespace'/>", "<a xmlns='http://é/%7e?q#f'/>",
        "<a xmlns:xmlns='u'/>", "<xmlns:a/>", "<a b:c:d='1'/>",
        "<a xmlns:p='http://www.w3.org/XML/1998/namespace'/>", "<a xmlns='http://www.w3.org/XML/1998/namespace'/>",
        "<a xmlns:p='http://www.w3.org/2000/xmlns/'/>",
    ])
    func `names keep their prefixes as Foundation keeps them`(_ text: String) {
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
    }

    @Test(arguments: [
        "<!DOCTYPE a [<!ENTITY e 'v&#65;'>]><a b='&e;'>1&e;2</a>", "<!DOCTYPE a [<!ENTITY e '<b>q</b>'>]><a>1&e;2</a>",
        "<!DOCTYPE a [<!ENTITY e SYSTEM 'f.txt'>]><a>1&e;2</a>", "<!DOCTYPE a SYSTEM 'f.dtd'><a>1&u;2</a>",
        "<!DOCTYPE a SYSTEM 'f.dtd'><a>1</a>", "<!DOCTYPE a [<!ELEMENT a ANY>]><a> <b/> </a>",
        "<!DOCTYPE a PUBLIC '-//W3C//DTD XHTML 1.0 Strict//EN' 'f.dtd'><a>1</a>",
        "<!DOCTYPE a [<!ELEMENT a (b, (c | d)*)><!-- e --><?f g?>]><a/>",
        "<!DOCTYPE a [<!ELEMENT a (#PA)>]><a/>", "<!DOCTYPE a [<!ELEMEa ANY>]><a/>", "<!DOCTYPE a [garbage]><a/>",
    ])
    func `a document type reads as Foundation reads it`(_ text: String) {
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
    }

    @Test(arguments: [
        " ", "x", "<a>&u;</a>", "<a/>junk", "<a/><b/>", "<a><b></a>", "<a>", "<a>\u{1}</a>", "<a>\u{FFFE}</a>", "<a>]]></a>",
        " <?xml version='1.0'?><a/>", "<?xml version='1.1'?><a/>", "<?xml version='2.0'?><a/>",
        "<?xml version='1.0' standalone='maybe'?><a/>", "<a b='1' b='2'/>", "<a xmlns='' xmlns=''/>", "<a b='<'/>", "<a b=1/>", "<a b='1'c='2'/>",
        "<a><?XML x?></a>", "<1/>", "<a>&#0;</a>", "<a><!-- -- --></a>", "<a/>\0",
    ])
    func `a fault is the one Foundation reports`(_ text: String) {
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
    }

    @Test(arguments: [
        ("utf-8", String.Encoding.utf8), ("UTF-16", .utf16), ("utf-16", .utf16LittleEndian), ("utf-16", .utf16BigEndian),
        ("iso-8859-1", .isoLatin1), ("us-ascii", .utf8), ("windows-1252", .windowsCP1252), ("foo", .utf8), ("utf-16", .utf8),
        ("utf-8", .isoLatin1),
    ])
    func `an encoding is read as Foundation reads it`(_ name: String, _ encoding: String.Encoding) throws {
        let data = try #require("<?xml version='1.0' encoding='\(name)'?><a b='é'>é</a>".data(using: encoding))
        #expect(Self.read(data) == Self.reference(data))
    }

    @Test(arguments: [255, 256, 257, 300])
    func `nesting is as deep as Foundation's`(_ depth: Int) {
        let text = String(repeating: "<a>", count: depth) + String(repeating: "</a>", count: depth)
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
    }

    // Foundation's parser on Linux crashes on these two.
    @Test func `an attribute takes its declared type and default`() throws {
        let text = "<!DOCTYPE a [<!ATTLIST a k CDATA 'd' n NMTOKENS #IMPLIED>]><a n='  x   y '/>"
        #expect(try AEXMLDocument(xml: text).root.attributes == ["k": "d", "n": "x y"])
        #if !canImport(FoundationXML)
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
        #endif
    }

    // XML 1.0 makes declaring it a validity constraint; Foundation's parser reports error 26.
    @Test func `a parameter entity needs no declaration`() throws {
        let text = "<!DOCTYPE a [<!ELEMENT a (#PCDATA)> %p;]><a>1</a>"
        #expect(try AEXMLDocument(xml: text).root.value == "1")
    }

    // XML 1.0 section 2.11 reads CR LF as one line feed; libxml2 2.15 keeps the CR in such a name.
    @Test(arguments: ["a:", "a:b:c"]) func `a line break ends a name with a colon`(_ name: String) throws {
        #expect(try AEXMLDocument(xml: "<\(name)\r\n/>").root.name == name)
    }

    // XML 1.0 section 2.10 has a parser pass on every character that is not markup; Foundation's on Apple platforms drops these.
    @Test(arguments: ["\u{FEFF}x", "1.5\u{FEFF}x", "é\u{FEFF}", "\u{FEFF}"])
    func `a zero width no-break space is kept`(_ value: String) throws {
        let root = try AEXMLDocument(xml: "<a b='\(value)'>\(value)</a>").root
        #expect(root.value.map { Array($0.unicodeScalars) } == Array(value.unicodeScalars))
        #expect(root.attributes["b"].map { Array($0.unicodeScalars) } == Array(value.unicodeScalars))
    }

    @Test func `an instruction may have no data`() throws {
        let text = "<a>x<?p?>y</a>"
        #expect(try AEXMLDocument(xml: text).root.value == "xy")
        #if !canImport(FoundationXML)
        #expect(Self.read(Data(text.utf8)) == Self.reference(Data(text.utf8)))
        #endif
    }
}
