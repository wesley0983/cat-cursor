import Foundation

/// Knows when you have worked long enough. It only looks at when the mouse or keyboard was last used.
struct BreakTimer {
    enum Event { case remind, welcome }
    static let rest = 300.0                                  // this long away counts as a break
    private var began: Double?, last = 0.0, reminded = false

    /// `now` is the clock on the wall in seconds, so the time a computer sleeps counts as a break too.
    mutating func step(_ now: Double, active: Bool, every: Double, quiet: Bool) -> Event? {
        guard let from = began, now >= last else { if active || began != nil { began = now; last = now; reminded = false }; return nil }
        if active {
            if now - last >= Self.rest { let back = reminded; began = now; last = now; reminded = false; return back ? .welcome : nil }
            last = now
        }
        // Once per stretch of work, and only while somebody is there to see it.
        if !reminded, !quiet, now - last < 20, now - from >= every { reminded = true; return .remind }
        return nil
    }
    mutating func reset() { self = BreakTimer() }
}

/// The cat's walk to a free corner to remind you, and back. It steers the cat with made-up mouse positions; the real pointer is left alone.
final class Visit {
    static let stay = 8.0
    let from: CGPoint, spot: CGPoint, exit: CGPoint
    private let come: Double, go: Double
    private var t = 0.0, leaving: Bool?

    init(from: CGPoint, spot: CGPoint, exit: CGPoint, k: CGFloat) {
        func time(_ a: CGPoint, _ b: CGPoint) -> Double { min(3, max(0.6, Double(hypot(a.x - b.x, a.y - b.y) / (150 * k)))) }
        self.from = from; self.spot = spot; self.exit = exit; come = time(from, spot); go = time(spot, exit)
    }
    /// A place in a lower corner, away from the pointer, and the edge of the screen beside it.
    static func corner(_ s: CGRect, pointer: CGPoint, k: CGFloat) -> (spot: CGPoint, edge: CGPoint) {
        let y = s.minY + 45 * k, right = CGPoint(x: s.maxX - 125 * k, y: y), left = CGPoint(x: s.minX + 125 * k, y: y)
        let near = abs(pointer.x - right.x) < 200 * k && pointer.y < y + 250 * k
        return near ? (left, CGPoint(x: s.minX - 90 * k, y: y)) : (right, CGPoint(x: s.maxX + 90 * k, y: y))
    }
    /// nil when it is over. `hide`: you are typing, so the cat walks off the screen instead of coming back to the pointer.
    func step(_ dt: Double, hide: Bool) -> MouseSample? {
        let was = t - come; t += dt; let u = t - come
        var m = MouseSample()
        func between(_ a: CGPoint, _ b: CGPoint, _ f: Double) -> CGPoint { let f = CGFloat(max(0, min(1, f))); return CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f) }
        if u < Self.stay {
            m.p = between(from, spot, t / come)
            for (at, act) in [(0.7, Act.meow), (2.1, .stretch), (5.6, .stretch)] where was < at && u >= at { m.order = act }
            return m
        }
        if leaving == nil { leaving = hide }
        guard leaving == true, u < Self.stay + go else { return nil }
        m.p = between(spot, exit, (u - Self.stay) / go); return m
    }
    var left: Bool { leaving == true }
}
