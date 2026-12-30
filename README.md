# tadija-AEXML

A fork of [tadija/AEXML](https://github.com/tadija/AEXML) 4.8.0: its API over rule.codes' packages. Not affiliated with tadija.

The original is the work of tadija, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Marko Tadić's [AEXML](https://github.com/tadija/AEXML) 4.8.0, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `AEXML`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| Reading: `AEXMLDocument(xml:)`, `loadXML` | [w3c-xml](https://github.com/rule-codes/w3c-xml), rule.codes' reader of XML 1.0, whose elements become `AEXMLElement`s |
| The same for a document with a fault, a CDATA section, a namespace declaration that binds a reserved name, a document type whose internal subset declares an entity, one nested deeper than 256 elements or longer than ten million bytes, and one read with `shouldProcessNamespaces`, `shouldReportNamespacePrefixes` or `shouldResolveExternalEntities` | Foundation's `XMLParser`, as in the original, so each error is the one it gives |
| `AEXMLElement`, `AEXMLDocument`, `AEXMLOptions`, `AEXMLError`, the result builders and writing XML | the original's code |

```swift
// The original
.package(url: "https://github.com/tadija/AEXML.git", from: "4.8.0")
.product(name: "AEXML", package: "AEXML")

// This fork
.package(url: "https://github.com/rule-forks/tadija-AEXML", branch: "main")
.product(name: "AEXML", package: "tadija-AEXML")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"AEXML"` alone also changes to `.product(…)` as above: SwiftPM accepts the short name only where the package has the product's name.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/tadija/AEXML.git --mirror https://github.com/rule-forks/tadija-AEXML
```

This works for a dependency that writes `.product(name: "AEXML", package: "AEXML")`. It does not work for one that writes `"AEXML"` alone, because SwiftPM then finds no package of that name; that dependency must change its manifest first. Without a mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## Notice

The names, the tests and the code marked above as the original's are Marko Tadić's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

`rule codes fork input` gives both packages the same XML documents and options, made from a seed by `Tests/Same Input`, and finds the differences listed below and no other.

## What differs from AEXML 4.8.0

- input `an instruction with no data` on Linux: XML 1.0 allows one, such as `<?p?>`, and it is read here. Foundation's parser on Linux ends the process of the original.
- input `a notation declaration` on Linux: XML 1.0 allows one in a document type, and the document is read here. Foundation's parser on Linux ends the process of the original.
- input `an attribute list declaration` on Linux: XML 1.0 allows one, and its types and defaults are applied here. Foundation's parser on Linux ends the process of the original for an attribute without a default.
- input `a reference to an undeclared parameter entity`: XML 1.0 makes declaring it a validity constraint, not one of well-formedness, so the document is read here. The original reports Foundation's error for an undeclared entity.
- input `a line break after a name with a colon` on Linux: XML 1.0 reads CR LF as one line feed, so a name such as `a:` ends before it, and it does here. Foundation's parser with libxml2 2.15, as in the `swift:6.4` image, keeps the carriage return in the name. Documents the fork hands to Foundation read as in the original.
- input `a zero width no-break space` on macOS: XML 1.0 has a parser pass on every character that is not markup, so U+FEFF in a value is kept here. Foundation's parser on Apple platforms drops one that starts an attribute value or a piece of text. Documents the fork hands to Foundation read as in the original.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
