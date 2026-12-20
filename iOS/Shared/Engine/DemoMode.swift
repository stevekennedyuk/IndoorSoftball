#if DEBUG
import Foundation

/// Debug-only demo data for App Store screenshots (see AppStore/capture_screenshots.sh).
/// Never compiled into Release builds.
///
/// Set the launch environment variable `IS_DEMO` to choose what is on screen:
///   live     indoor game, Top 2, clock running
///   timeup   indoor game, Top 2, time up (0:00)
///   final    finished indoor game (Owls win 17 – 16)
///   outdoor  outdoor scoring game in progress
///   newgame  the New Game sheet, with a few games in History
///   history  the History tab
///   play     App Store preview: Bottom 2 with 22 s left, the Owls' last points are
///            scored live, time runs out, then the final result (about 28 s)
///
/// The game is played through GameStore's own scoring calls, with timestamps in
/// the past, so every number on screen comes from the real rules engine.
@MainActor
enum DemoMode {
    static var screen: String? { ProcessInfo.processInfo.environment["IS_DEMO"] }

    private struct Ev {
        let kind: ScoreEventKind
        var runners = 0
    }
    private static let plus = Ev(kind: .adjustPlus), minus = Ev(kind: .adjustMinus)
    private static let hr = Ev(kind: .homeRun), oc = Ev(kind: .outAtHomeByCatcher)
    private static func hrWith(_ n: Int) -> Ev { Ev(kind: .homeRun, runners: n) }
    private static func times(_ n: Int, _ e: Ev) -> [Ev] { Array(repeating: e, count: n) }

    // Hawks (away) 16 – Owls (home) 17, as on the earlier App Store images.
    private static let top1 = [hr] + times(6, plus) + times(2, minus)          // +11 −2 = 9
    private static let bottom1 = times(8, plus) + [oc]                          // +8 −2 = 6
    private static let top2Live = [hr, plus, plus, minus, minus]                // +7 −2 = 5
    private static let top2Full = top2Live + [plus, plus]                       // +9 −2 = 7
    private static let bottom2 = [hr] + times(7, plus) + [minus]                // +12 −1 = 11

    static func seed(_ store: GameStore) {
        guard let screen else { return }
        store.discardGame()
        store.deleteHistory(ids: Set(store.history.map(\.id)))
        var settings: GameSettings = screen == "outdoor" ? .outdoor : .indoor
        settings.awayName = "Hawks"
        settings.homeName = "Owls"
        settings.location = "Sports Hall"
        store.settings = settings
        let now = Date()

        if screen == "history" || screen == "newgame" {
            pastGame(store, away: "Kestrels", home: "Hawks", at: now.addingTimeInterval(-9 * 86400),
                     halves: [times(9, plus), times(7, plus) + [oc], times(10, plus) + [minus], [hr] + times(3, plus)])
            pastGame(store, away: "Owls", home: "Falcons", at: now.addingTimeInterval(-6 * 86400),
                     halves: [[hr] + times(4, plus), times(8, plus), times(6, plus) + [minus, minus], [hr, hr] + times(2, plus)])
            pastGame(store, away: "Hawks", home: "Owls", at: now.addingTimeInterval(-2 * 86400),
                     halves: [top1, bottom1, top2Full, bottom2])
            store.settings = settings // pastGame changes the remembered names
        }

        switch screen {
        case "live":
            let start = playOpening(store, now: now, currentStartedAgo: 133)
            events(store, top2Live, from: start)
        case "timeup":
            let start = playOpening(store, now: now, currentStartedAgo: 320)
            events(store, top2Full, from: start)
            store.tick(at: now)
        case "final":
            let start = playOpening(store, now: now.addingTimeInterval(-700), currentStartedAgo: 0)
            store.startClock(at: start)
            events(store, top2Full, from: start)
            store.startNextHalf(at: start.addingTimeInterval(305))
            let b2 = start.addingTimeInterval(330)
            store.startClock(at: b2)
            events(store, bottom2, from: b2)
            store.finishGame(at: b2.addingTimeInterval(300))
        case "outdoor":
            store.newGame(awayName: "Hawks", homeName: "Owls", location: "Riverside Park", at: now.addingTimeInterval(-900))
            let t1 = now.addingTimeInterval(-800)
            store.startClock(at: t1)
            events(store, [plus, plus, hrWith(2), plus], from: t1)
            store.startNextHalf(at: t1.addingTimeInterval(300))
            let b1 = now.addingTimeInterval(-150)
            store.startClock(at: b1)
            events(store, [plus, hrWith(1), plus], from: b1)
        case "play":
            let start = playOpening(store, now: now.addingTimeInterval(-700), currentStartedAgo: 0)
            store.startClock(at: start)
            events(store, top2Full, from: start)
            store.startNextHalf(at: start.addingTimeInterval(305))
            let b2 = now.addingTimeInterval(-278)          // 22 s left on the clock
            store.startClock(at: b2)
            events(store, [hr, plus, plus], from: b2)
            let live: [(Double, Ev)] = [(2.5, plus), (5.5, minus), (8.0, plus), (10.5, plus), (13.0, plus), (16.0, plus)]
            Task { @MainActor in
                var t = 0.0
                for (at, e) in live {
                    try? await Task.sleep(for: .seconds(at - t)); t = at
                    store.record(e.kind, runnersOn: e.runners)
                }
                try? await Task.sleep(for: .seconds(25.0 - t))
                store.finishGame()
            }
        default:
            break // newgame, history: handled by the views
        }
    }

    /// Plays Top 1 and Bottom 1 of the Hawks v Owls game and starts Top 2's clock
    /// `currentStartedAgo` seconds before `now`. Returns when Top 2 started.
    @discardableResult
    private static func playOpening(_ store: GameStore, now: Date, currentStartedAgo: TimeInterval) -> Date {
        let top2Start = now.addingTimeInterval(-currentStartedAgo)
        let t1 = top2Start.addingTimeInterval(-700)
        store.newGame(awayName: "Hawks", homeName: "Owls", location: "Sports Hall", at: t1.addingTimeInterval(-60))
        store.startClock(at: t1)
        events(store, top1, from: t1)
        store.startNextHalf(at: t1.addingTimeInterval(305))
        let b1 = t1.addingTimeInterval(340)
        store.startClock(at: b1)
        events(store, bottom1, from: b1)
        store.startNextHalf(at: b1.addingTimeInterval(305))
        if currentStartedAgo > 0 { store.startClock(at: top2Start) }
        return top2Start
    }

    private static func pastGame(_ store: GameStore, away: String, home: String, at start: Date, halves: [[Ev]]) {
        store.newGame(awayName: away, homeName: home, location: "Sports Hall", at: start)
        var t = start.addingTimeInterval(60)
        for (i, half) in halves.enumerated() {
            store.startClock(at: t)
            events(store, half, from: t)
            if i < halves.count - 1 { store.startNextHalf(at: t.addingTimeInterval(305)) }
            t = t.addingTimeInterval(340)
        }
        store.finishGame(at: t)
        store.closeFinishedGame()
    }

    private static func events(_ store: GameStore, _ evs: [Ev], from start: Date) {
        for (k, e) in evs.enumerated() {
            store.record(e.kind, runnersOn: e.runners, at: start.addingTimeInterval(Double(k + 1) * 14))
        }
    }
}
#endif
