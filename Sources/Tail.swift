import simd

/// The plain tail: the curve that the pose asks for, as the direction of every bone from the base to the tip.
func tailCurve(_ p: Pose, _ time: Float) -> [V3] {
    let n = Tail.bones
    var el = p.tailUp, sd = p.tailSide
    return (0..<n).map { i in
        let d = V3(-cos(el) * cos(sd), cos(el) * sin(sd), sin(el))
        // Curls more towards the tip, with a slow wave running down it.
        let u = Float(i) / Float(n - 1), share = 7 / Float(n) * (0.55 + 0.9 * u)
        el += p.tailCurl * 1.16 * share; sd += (p.tailSideCurl + p.tailWave * sin(time * 3.2 - u * 3.4)) * share
        return d
    }
}

/// Gives the tail a life of its own on top of the pose. Moves without a style here keep the plain curve.
struct Tail {
    static let bones = 18
    enum Style { case plain, quiver, swing, lash, sweep, twitch, trail }
    static func style(_ act: Act, _ pose: Pose, lively: Bool) -> Style {
        guard lively else { return .plain }
        switch act {
        case .idle, .walk: return .swing                       // a big soft S
        case .purr: return .quiver                             // straight up and trembling: happy to see you
        case .play: return abs(pose.rollX) > 0.3 ? .plain : .lash   // on its back the tail lies still
        case .sit, .loading: return .sweep                     // a sweep, a pause, now and then a flick
        case .sleep: return .twitch                            // dreaming
        case .run: return .trail                               // streams behind, late in the turns
        default: return .plain
        }
    }

    private(set) var dirs: [V3] = []                           // what the rig draws; empty = the plain curve
    private(set) var style = Style.plain
    private var gap: [V3] = []                                 // what is left of the last style, fading out
    private var bend: [V2] = [], speed: [V2] = []              // up and sideways angle of each bone, on springs
    private var wave: Float = 0, face: Float = 0, swing: Float = 0, swingSpeed: Float = 0
    private var next: Float = 0, sweep: Float = 0, sweepTo: Float = 0, flickAt: Float = -9, flicks: Float = 2, flickBy: Float = 0

    mutating func reset() { self = Tail() }

    mutating func step(_ dt: Float, lively: Bool, act: Act, t: Float, time: Float, pose: Pose, heading: Float, side: Float, push: Float) {
        guard dt > 0 else { return }
        let new = Self.style(act, pose, lively: lively), fresh = dirs.isEmpty, changed = new != style || fresh
        let turned = fresh ? 0 : wrapAngle(heading - face); face = heading
        if changed { style = new; next = time + 0.5; sweep = 0; sweepTo = 0; flickAt = -9; bend = []; swing = 0; swingSpeed = 0 }
        wave = (wave + dt * (style == .lash ? 10.5 : style == .quiver ? 4.2 : 6.4 + 0.45 * cos(time * 1.3))).truncatingRemainder(dividingBy: 4 * .pi)

        let want: [V3]
        switch style {
        case .plain: want = tailCurve(pose, time)
        case .quiver, .swing, .lash: want = excited(dt, t, time, turned, push)
        case .sweep, .twitch, .trail: want = loose(dt, time, pose, turned, side, push)
        }
        if fresh { gap = want.map { _ in V3() } } else if changed { gap = zip(dirs, want).map { $0 - $1 } }
        let fade = exp(-11 * dt)
        for i in gap.indices { gap[i] *= fade }
        dirs = zip(want, gap).map { w, g in let d = w + g, l = simd_length(d); return l > 0.05 ? d / l : w }
    }

    /// A wave that starts at the base, so the middle bends as much as the tip.
    private mutating func excited(_ dt: Float, _ t: Float, _ time: Float, _ turned: Float, _ push: Float) -> [V3] {
        // The tail is late when the body turns, then swings past.
        if style == .swing {
            swing = max(-0.8, min(0.8, swing + turned * 0.7))
            let steps = max(1, Int((dt * 240).rounded(.up))), h = min(dt, 0.05) / Float(steps), w: Float = 11
            for _ in 0..<steps { swingSpeed = (swingSpeed - w * w * h * swing) / (1 + 2 * 0.4 * w * h); swing += swingSpeed * h }
        }
        return (0..<Self.bones).map { i in
            let u = Float(i) / Float(Self.bones - 1), grow = smooth(u / 0.45)
            var up: Float, lean: Float
            switch style {
            case .quiver:
                let on = smooth(t / 0.15) * (1 - smooth((t - 1.55) / 0.4))
                let slow = sin(wave - u * 3) * (0.12 + 0.42 * grow), shake = sin(t * 40 - u * 4.2) * (0.1 + 0.24 * grow) * on
                up = 1.42 + 0.16 * sin(wave - 1.2 - u * 2.6) * grow + 0.75 * u * u * u; lean = slow * (1 - 0.45 * on) + shake
            case .swing:
                up = 1.2 + 0.24 * sin(wave * 0.5 - u * 3) * grow + 0.35 * u * u - push * 0.3 * u
                lean = sin(wave - u * 3.9) * (0.22 + 0.75 * grow) * (0.53 + 0.09 * sin(time * 0.9)) + swing * u
            default:
                let c = frac(t / 3.2), go = 0.35 + 0.65 * smooth(c / 0.12) * (1 - smooth((c - 0.72) / 0.12))
                up = 0.42 + 0.2 * sin(wave * 0.5 - u * 2.4) * grow + 0.35 * u * u; lean = sin(wave - u * 2.9) * (0.28 + 0.72 * grow) * go
            }
            // Leaning sideways, not turning: a raised tail that only turns would look like a stick.
            return V3(-cos(up) * cos(lean), sin(lean), sin(up) * cos(lean))
        }
    }

    /// Calm tails: every bone hangs on its own spring, softer towards the tip.
    private mutating func loose(_ dt: Float, _ time: Float, _ pose: Pose, _ turned: Float, _ side: Float, _ push: Float) -> [V3] {
        func flick(_ count: ClosedRange<Int>, _ by: ClosedRange<Float>) { flickAt = time; flicks = Float(Int.random(in: count)); flickBy = .random(in: by) * (Bool.random() ? 1 : -1) }
        if time > next {
            let dice = Float.random(in: 0...1)
            if style == .twitch { flick(1...2, 0.9...1.2); next = time + .random(in: 3.5...6) }
            else if style == .trail { next = time + 1 }
            else if dice < 0.5 { let far = Float.random(in: 0.25...0.6); sweepTo = sweep > 0 ? -far : far; next = time + .random(in: 1.1...2.2) }
            else if dice < 0.85 { flick(1...3, 0.6...1); next = time + .random(in: 1.2...2.6) }
            else { next = time + .random(in: 1...2) }
        }
        sweep += (sweepTo - sweep) * (1 - exp(-3.2 * dt))
        // A flick: a few quick curls of the tip that die away.
        let f = time - flickAt, long = flicks / 2.6, curl = f > 0 && f < long ? sin(f * 2.6 * 2 * .pi) * (1 - f / long * 0.6) * flickBy : 0
        var el = pose.tailUp, sd = style == .sweep ? 0.85 * side : pose.tailSide
        let up = style == .sweep ? 0.07 : pose.tailCurl, out = style == .sweep ? 0.25 * side : pose.tailSideCurl, ripple: Float = style == .trail ? 0.2 : 0
        let goal: [V2] = (0..<Self.bones).map { i in
            let u = Float(i) / Float(Self.bones - 1), share = 7 / Float(Self.bones) * (0.55 + 0.9 * u), tip = smooth((u - 0.45) / 0.55)
            var a = V2(el + abs(curl) * tip * 0.9, sd + sweep * (0.15 + 1.9 * u) + curl * tip * 1.1)
            if style == .sweep { a.x += 0.55 * u * u * u * (0.6 + 0.4 * sin(time * 0.8)) }       // the tip rests a little off the floor
            if style == .twitch { a.x += max(0, sin(time * 1.6)) * 0.12 * u }
            el += up * 1.16 * share; sd += (out + ripple * sin(time * 3.2 - u * 3.4)) * share
            return a
        }
        if bend.count != goal.count { bend = goal; speed = goal.map { _ in V2() } }
        let d = min(dt, 0.05), steps = max(1, Int((d * 240).rounded(.up))), h = d / Float(steps)
        for i in goal.indices {
            let u = Float(i) / Float(Self.bones - 1), w = 24 - 15 * u, c = 0.75 - 0.45 * u, room = 0.15 + 1.35 * u
            bend[i].y += turned * 0.95 * u; speed[i].x -= push * 156 * u * d          // the tip stays behind while the body turns
            for _ in 0..<steps { speed[i] = (speed[i] + (goal[i] - bend[i]) * (w * w * h)) / (1 + 2 * c * w * h); bend[i] += speed[i] * h }
            bend[i] = goal[i] + simd_clamp(bend[i] - goal[i], V2(-room * 0.6, -room), V2(room * 0.6, room))
        }
        return bend.map { V3(-cos($0.x) * cos($0.y), cos($0.x) * sin($0.y), sin($0.x)) }
    }
}
