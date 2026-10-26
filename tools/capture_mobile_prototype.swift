import AppKit
import WebKit

final class Capture: NSObject, WKNavigationDelegate {
    let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 390, height: 844))
    let output: URL
    let states = ["home", "care", "picker", "result", "closet"]
    var index = 0
    init(source: URL, output: URL) {
        self.output = output
        super.init()
        web.navigationDelegate = self
        web.loadFileURL(source, allowingReadAccessTo: source.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent())
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.web.evaluateJavaScript("JSON.stringify(verifyPrototypeFlow())") { value, error in
                if let error = error { self.fail(error.localizedDescription); return }
                print("FLOW_CHECKS \(value ?? "missing")")
                self.next()
            }
        }
    }
    func next() {
        guard index < states.count else { makeBoard(); print("MOBILE_PREVIEWS_READY"); NSApp.terminate(nil); return }
        let state = states[index]
        let script = "if(!document.getElementById('snapshot-style')){let s=document.createElement('style');s.id='snapshot-style';s.textContent='*{animation:none!important;transition:none!important}';document.head.appendChild(s)}; setReviewScreen('\(state)')"
        web.evaluateJavaScript(script) { _, error in
            if let error = error { self.fail(error.localizedDescription); return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.web.evaluateJavaScript("Array.from(document.images).every(x=>x.complete&&x.naturalWidth>0)") { value, error in
                    guard error == nil, let ready = value as? Bool, ready else { self.fail("Missing image on \(state)"); return }
                    self.snapshot(state)
                }
            }
        }
    }
    func snapshot(_ state: String) {
        let config = WKSnapshotConfiguration()
        config.rect = NSRect(x: 0, y: 0, width: 390, height: 844)
        web.takeSnapshot(with: config) { image, error in
            guard let image = image, let data = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: data), let png = bitmap.representation(using: .png, properties: [:]) else { self.fail(error?.localizedDescription ?? "No snapshot"); return }
            do { try png.write(to: self.output.appendingPathComponent("mobile-\(state).png")) }
            catch { self.fail(error.localizedDescription); return }
            print("CAPTURED \(state)"); self.index += 1; self.next()
        }
    }
    func makeBoard() {
        let board = NSImage(size: NSSize(width: 824, height: 1810))
        board.lockFocus()
        NSColor(calibratedRed: 0.93, green: 0.89, blue: 0.83, alpha: 1).setFill()
        NSRect(x: 0, y: 0, width: 824, height: 1810).fill()
        let titles = ["1 · Ana ekran", "2 · Leke bakımı", "3 · Ürün seçimi", "4 · Sonraki adım"]
        let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 16, weight: .semibold), .foregroundColor: NSColor.darkGray]
        for i in 0..<4 {
            let x = CGFloat(17 + (i % 2) * 400), top = CGFloat(24 + (i / 2) * 890)
            (titles[i] as NSString).draw(at: NSPoint(x: x, y: 1810 - top - 18), withAttributes: attributes)
            if let image = NSImage(contentsOf: output.appendingPathComponent("mobile-\(states[i]).png")) {
                image.draw(in: NSRect(x: x, y: 1810 - top - 32 - 844, width: 390, height: 844))
            }
        }
        board.unlockFocus()
        if let data = board.tiffRepresentation, let bitmap = NSBitmapImageRep(data: data), let png = bitmap.representation(using: .png, properties: [:]) {
            do { try png.write(to: output.appendingPathComponent("mobile-flow-board.png")) }
            catch { fail(error.localizedDescription) }
        }
    }
    func fail(_ text: String) { print("CAPTURE_ERROR \(text)"); exit(1) }
}
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
guard CommandLine.arguments.count >= 3 else { print("usage: capture_mobile_prototype source.html output-directory"); exit(1) }
let source = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let capture = Capture(source: source, output: output)
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 844), styleMask: [.borderless], backing: .buffered, defer: false)
window.contentView = capture.web
window.orderFrontRegardless()
app.run()
