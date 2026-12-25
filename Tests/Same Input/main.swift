import AEXML
import Foundation

Same(
    make: Document.init,
    show: \.shown,
    causes: Document.causes,
    operations: [
        ("read into elements", { try Reading.tree($0) }),
        ("read, keeping white space", { try Reading.tree($0.keepingWhitespace) }),
        ("read text with an encoding", { try Reading.text($0) }),
        ("ask the elements", { try Reading.asked($0) }),
        ("write what was read, and read it again", { try Writing.again($0) }),
        ("build elements, write them, and read them again", { try Writing.built($0) }),
    ]
).run()
