// macOS: swift tools/make_motion_gif.swift /tmp/laundry-motion /tmp/laundry-fold.gif
// Encodes Godot-rendered frames using system ImageIO; no downloaded dependencies.
import Foundation
import ImageIO

guard CommandLine.arguments.count == 3 || CommandLine.arguments.count == 4 else {
    fatalError("Usage: make_motion_gif.swift FRAME_DIRECTORY OUTPUT.gif [FRAME_DELAY]")
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
let frameDelay = CommandLine.arguments.count == 4 ? (Double(CommandLine.arguments[3]) ?? 0.04) : 0.04
let frames = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
    .filter { $0.lastPathComponent.hasPrefix("frame-") && $0.pathExtension == "png" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }
guard !frames.isEmpty,
      let destination = CGImageDestinationCreateWithURL(output as CFURL, "com.compuserve.gif" as CFString, frames.count, nil) else {
    fatalError("No frames or cannot create output")
}
CGImageDestinationSetProperties(destination, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
for (index, frame) in frames.enumerated() {
    guard let source = CGImageSourceCreateWithURL(frame as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("Cannot read \(frame.path)") }
    let delay = (index == 0 || index == frames.count - 1) ? 0.7 : frameDelay
    CGImageDestinationAddImage(destination, image, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: delay]] as CFDictionary)
}
guard CGImageDestinationFinalize(destination) else { fatalError("GIF export failed") }
print("Saved \(output.path)")
