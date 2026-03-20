import AppKit

extension NSColor {
    convenience init?(hex: String) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h.removeFirst() }
        guard h.count == 6, let val = UInt64(h, radix: 16) else { return nil }
        let r = CGFloat((val >> 16) & 0xFF) / 255.0
        let g = CGFloat((val >> 8) & 0xFF) / 255.0
        let b = CGFloat(val & 0xFF) / 255.0
        self.init(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }

    var sRGB: NSColor? {
        usingColorSpace(.sRGB)
    }

    var hexString: String {
        guard let c = sRGB else { return "#000000" }
        let r = Int(round(c.redComponent * 255))
        let g = Int(round(c.greenComponent * 255))
        let b = Int(round(c.blueComponent * 255))
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    var rgbString: String {
        guard let c = sRGB else { return "rgb(0, 0, 0)" }
        let r = Int(round(c.redComponent * 255))
        let g = Int(round(c.greenComponent * 255))
        let b = Int(round(c.blueComponent * 255))
        return "rgb(\(r), \(g), \(b))"
    }

    var hslString: String {
        guard let c = sRGB else { return "hsl(0, 0%, 0%)" }
        var h: CGFloat = 0
        var s: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        c.getHue(&h, saturation: &s, brightness: &b, alpha: &a)

        // Convert HSB to HSL
        let l = b * (1 - s / 2)
        let sHSL: CGFloat
        if l == 0 || l == 1 {
            sHSL = 0
        } else {
            sHSL = (b - l) / min(l, 1 - l)
        }

        let hDeg = Int(round(h * 360))
        let sPct = Int(round(sHSL * 100))
        let lPct = Int(round(l * 100))
        return "hsl(\(hDeg), \(sPct)%, \(lPct)%)"
    }
}

func copyToClipboard(_ string: String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(string, forType: .string)
}
