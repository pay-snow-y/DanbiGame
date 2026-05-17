//
//  RainCatchGame.swift
//  DanbiGame
//

import Combine
import Foundation
import SwiftUI

enum GamePhase {
    case ready
    case playing
    case finished
}

struct Raindrop: Identifiable, Equatable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
    var size: CGFloat
    var isGolden: Bool
}

@MainActor
final class RainCatchGame: ObservableObject {
    static let totalTime: Int = 30
    static let maxMissed: Int = 5

    @Published private(set) var phase: GamePhase = .ready
    @Published private(set) var score: Int = 0
    @Published private(set) var timeRemaining: Int = RainCatchGame.totalTime
    @Published private(set) var missed: Int = 0
    @Published private(set) var drops: [Raindrop] = []

    private var frameTimer: Timer?
    private var secondTimer: Timer?
    private var spawnAccumulator: CGFloat = 0

    func start() {
        score = 0
        missed = 0
        timeRemaining = Self.totalTime
        drops.removeAll()
        spawnAccumulator = 0
        phase = .playing
        startTimers()
    }

    func tap(id: UUID) {
        guard phase == .playing,
              let idx = drops.firstIndex(where: { $0.id == id }) else { return }
        let drop = drops[idx]
        score += drop.isGolden ? 5 : 1
        drops.remove(at: idx)
    }

    private func startTimers() {
        stopTimers()

        let frame = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor [self] in self.tick(dt: 1.0 / 60.0) }
        }
        let second = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor [self] in self.tickSecond() }
        }
        RunLoop.main.add(frame, forMode: .common)
        RunLoop.main.add(second, forMode: .common)
        frameTimer = frame
        secondTimer = second
    }

    private func stopTimers() {
        frameTimer?.invalidate()
        secondTimer?.invalidate()
        frameTimer = nil
        secondTimer = nil
    }

    private func tickSecond() {
        guard phase == .playing else { return }
        timeRemaining -= 1
        if timeRemaining <= 0 {
            finish()
        }
    }

    private func tick(dt: CGFloat) {
        guard phase == .playing else { return }

        for i in drops.indices {
            drops[i].y += drops[i].speed * dt
        }

        drops.removeAll { drop in
            if drop.y >= 1.05 {
                if !drop.isGolden { missed += 1 }
                return true
            }
            return false
        }

        if missed >= Self.maxMissed {
            finish()
            return
        }

        let elapsed = CGFloat(Self.totalTime - timeRemaining)
        let difficulty = 1.0 + elapsed / CGFloat(Self.totalTime)
        spawnAccumulator += dt * difficulty

        let spawnInterval: CGFloat = 0.40
        while spawnAccumulator >= spawnInterval {
            spawnAccumulator -= spawnInterval
            spawnDrop(difficulty: difficulty)
        }
    }

    private func spawnDrop(difficulty: CGFloat) {
        let isGolden = Int.random(in: 0..<14) == 0
        let baseSpeed = CGFloat.random(in: 0.32...0.52)
        let drop = Raindrop(
            x: CGFloat.random(in: 0.06...0.94),
            y: -0.05,
            speed: baseSpeed * min(difficulty, 1.8),
            size: isGolden ? 50 : CGFloat.random(in: 30...42),
            isGolden: isGolden
        )
        drops.append(drop)
    }

    private func finish() {
        stopTimers()
        drops.removeAll()
        phase = .finished
    }

    deinit {
        frameTimer?.invalidate()
        secondTimer?.invalidate()
    }
}
