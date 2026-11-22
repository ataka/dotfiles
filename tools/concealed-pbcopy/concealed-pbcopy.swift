import AppKit

let concealed = NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")
let data = FileHandle.standardInput.readDataToEndOfFile()
let text = String(decoding: data, as: UTF8.self)

let pb = NSPasteboard.general
pb.declareTypes([.string, concealed], owner: nil)
pb.setString(text, forType: .string)
pb.setData(Data(), forType: concealed)