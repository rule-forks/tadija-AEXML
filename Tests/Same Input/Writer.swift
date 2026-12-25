import Foundation

struct Writer {
    var random: Random
    var count = 0

    mutating func document(declaring encoding: String?) -> String {
        if random.chance(1) { return random.pick(["", " ", "x", "<a/>", "<?xml version='1.0'?>", "<!---->", "\n<a/>"]) }
        var text = ""
        if let encoding {
            let version = random.chance(94) ? "1.0" : random.pick(["1.1", "1.2", "2.0"])
            let standalone = random.chance(20) ? " standalone='\(random.pick(["yes", "no", "maybe"]))'" : ""
            text += "<?xml version='\(version)' encoding='\(encoding)'\(standalone)?>"
        }
        text += miscellany()
        if random.chance(10) { text += doctype() + miscellany() }
        if random.number(0...199) == 0 {
            let depth = random.chance(50) ? random.number(250...262) : random.number(1...600)
            text += String(repeating: "<d>", count: depth) + content(depth: 5) + String(repeating: "</d>", count: depth)
        } else if random.number(0...3999) == 0 {
            let length = random.chance(50) ? random.number(9_999_900...10_000_100) : random.number(100_000...1_000_000)
            text += "<l>" + String(repeating: "x y\n", count: length / 4) + "</l>"
        } else if random.number(0...199) == 0 {
            text += "<w>" + (0..<random.number(200...2000)).map { "<i n='\($0)'>\($0)</i>" }.joined(separator: "\n") + "</w>"
        } else {
            text += element(depth: 0)
        }
        return text + miscellany()
    }

    mutating func space() -> String {
        random.pick(["", "", "", " ", "\n", "  ", "\n\t", "\r\n", "\r", "\t"])
    }

    mutating func miscellany() -> String {
        var text = space()
        while random.chance(15) {
            text += random.pick(["<!-- c -->", "<!---->", "<?p q?>", "<?p?>", "<!--\n<x>\n-->", "<?xml-stylesheet href='a'?>"])
            text += space()
        }
        return text
    }

    mutating func doctype() -> String {
        let root = random.pick(["a", "root", "r"])
        switch random.number(0...10) {
        case 0: return "<!DOCTYPE \(root)>"
        case 1: return "<!DOCTYPE \(root) SYSTEM 'no-such-file.dtd'>"
        case 2: return "<!DOCTYPE \(root) PUBLIC '-//X//DTD X//EN' 'no-such-file.dtd'>"
        case 3: return "<!DOCTYPE \(root) [<!ELEMENT a ANY><!ELEMENT b (#PCDATA)>]>"
        case 4: return "<!DOCTYPE \(root) [<!ENTITY e 'v&#65;w'><!ENTITY f '<b>q</b>'>]>"
        case 5: return "<!DOCTYPE \(root) [<!ENTITY e SYSTEM 'no-such-file.txt'><!ENTITY f 'f'>]>"
        case 6: return "<!DOCTYPE \(root) [<!ENTITY g '&e;&e;'><!ENTITY e 'ee'><!ENTITY f '&g;&g;'>]>"
        case 7: return "<!DOCTYPE \(root) [<!NOTATION n SYSTEM 'n'><!-- c -->]>"
        case 8: return "<!DOCTYPE \(root) [<!ATTLIST a x1 NMTOKENS #IMPLIED name CDATA 'd'>]>"
        case 9: return "<!DOCTYPE \(root) [<!ELEMENT a (#PCDATA|b)*> %p;]>"
        default: return "<!DOCTYPE \(root) [<!ATTLIST b _x ID #IMPLIED><!ATTLIST item A CDATA #FIXED '1'>]>"
        }
    }

    mutating func name() -> String {
        if random.chance(2) { return random.pick(["1a", "-a", ".a", "a b", "", "a<", "\u{B7}a", ":", ":a", "a:", "a:b:c", "xmlns:a", "xml:a"]) }
        if random.chance(12) { return random.pick(["p", "q", "xml", "r"]) + ":" + random.pick(["a", "b"]) }
        return random.pick(["a", "a", "b", "b", "item", "name", "é", "日本", "_x", "a-b.c", "A", "x1", "\u{10000}", "a\u{B7}", "Error"])
    }

    mutating func characters() -> String {
        var text = ""
        for _ in 0..<random.pick([1, 1, 1, 2, 3, 6]) {
            switch random.number(0...11) {
            case 0, 1, 2: text += random.pick(["x", "two words", "1", "-7", "1.5", "true", "FALSE", "0", "1e3", "nan", "é", "日本", "\u{1F600}", "e\u{301}"])
            case 3, 4: text += random.pick([" ", "  ", "\n", "\r\n", "\r", "\t", "\n\n  "])
            case 5: text += random.pick(["\u{85}", "\u{A0}", "\u{2028}", "\u{2029}", "\u{3000}", "\u{200B}", "\u{FEFF}", "\u{7F}", "\u{FFFD}", "\u{B}", "\u{C}"])
            case 6, 7: text += random.pick(["&lt;", "&gt;", "&amp;", "&apos;", "&quot;"])
            case 8: text += "&#\(random.pick([9, 10, 13, 32, 65, 127, 133, 160, 8232, 55295, 65533, 128512]));"
            case 9: text += "&#x\(random.pick(["9", "a", "D", "20", "41", "2028", "10FFFF"]));"
            case 10: text += random.chance(70) ? random.pick([">", "'", "\"", "]", "]]", "#"]) : random.pick(["&e;", "&f;", "&g;", "&u;", "&#0;", "&#1;", "&#xFFFE;", "]]>", "&", "<"])
            default: text += random.pick(["a b c", "&lt;![x]>", "  padded  "])
            }
        }
        return text
    }

    mutating func attributes() -> String {
        var text = ""
        while random.chance(25) {
            text += random.pick([" ", " ", "  ", "\n", "\t"])
            let quote = random.pick(["'", "\""])
            var value = random.chance(10) ? "" : characters()
            if random.chance(95) { value = value.replacingOccurrences(of: quote, with: "") }
            if random.chance(12) {
                let prefix = random.pick([":p", ":q", ":r", "", ":xml", ":xmlns"])
                let uri = random.pick(["u:a", "u:b", "http://é/%7e?q#f", "", "a b", "http://www.w3.org/XML/1998/namespace"])
                text += "xmlns\(prefix)=\(quote)\(uri)\(quote)"
            } else {
                text += name() + random.pick(["=", "=", "=", " = ", "\n="]) + quote + value + quote
            }
        }
        return text + space()
    }

    mutating func element(depth: Int) -> String {
        count += 1
        if random.chance(1) { return "<\(random.pick(["a:", "a:b:c"]))\r\n/>" }
        let name = name()
        var open = "<\(name)\(attributes())"
        if random.chance(10) { open += " xmlns:p='u:p' xmlns:q='u:q' xmlns:r='u:r'" }
        if random.chance(12) { return open + "/>" }
        let end = random.chance(99) ? name : self.name()
        return open + ">" + content(depth: depth) + "</\(end)\(random.chance(5) ? " " : "")>"
    }

    mutating func content(depth: Int) -> String {
        var text = ""
        for _ in 0..<random.pick([0, 1, 1, 2, 3, 4, 6]) {
            switch random.number(0...9) {
            case 0, 1, 2, 3 where depth < 5 && count < 40: text += element(depth: depth + 1)
            case 4: text += random.pick(["<!-- c -->", "<!---->", "<?p q?>", "<?p?>", "<!-- é -->"])
            case 5 where random.chance(40): text += "<![CDATA[" + random.pick(["", " ", "x", "<y>&z;", "a]]b", "\r\n", "é"]) + "]]>"
            case 6: text += space()
            default: text += characters()
            }
        }
        return text
    }
}
