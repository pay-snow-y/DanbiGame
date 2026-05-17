//
//  ContentView.swift
//  DanbiGame
//
//  Created by seyol on 2/3/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var game = RainCatchGame()
    @AppStorage("danbi.highScore") private var highScore: Int = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.18, blue: 0.38),
                    Color(red: 0.32, green: 0.55, blue: 0.85)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            switch game.phase {
            case .ready:
                StartScreen(highScore: highScore, onStart: game.start)
            case .playing:
                GameScreen(game: game)
            case .finished:
                GameOverScreen(
                    score: game.score,
                    highScore: max(game.score, highScore),
                    isNewRecord: game.score > 0 && game.score >= highScore,
                    onRestart: game.start
                )
            }
        }
        .onChange(of: game.phase) { _, newPhase in
            if newPhase == .finished, game.score > highScore {
                highScore = game.score
            }
        }
    }
}

private struct StartScreen: View {
    let highScore: Int
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cloud.rain.fill")
                .font(.system(size: 72))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

            Text("단비")
                .font(.system(size: 64, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("떨어지는 빗방울을 받아내세요")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.85))

            if highScore > 0 {
                Label("최고 점수 \(highScore)", systemImage: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(.yellow)
                    .padding(.top, 4)
            }

            Button(action: onStart) {
                Text("시작하기")
                    .font(.title2.bold())
                    .padding(.horizontal, 44)
                    .padding(.vertical, 14)
                    .background(.white)
                    .foregroundStyle(Color(red: 0.10, green: 0.18, blue: 0.38))
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
            }
            .padding(.top, 16)
        }
        .padding()
    }
}

private struct GameScreen: View {
    @ObservedObject var game: RainCatchGame

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(game.drops) { drop in
                    DropView(drop: drop, canvas: geo.size)
                        .onTapGesture { game.tap(id: drop.id) }
                }

                VStack(spacing: 8) {
                    HStack {
                        Label("\(game.score)", systemImage: "drop.fill")
                            .font(.title2.bold().monospacedDigit())
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(game.timeRemaining)s")
                            .font(.title2.bold().monospacedDigit())
                            .foregroundStyle(.white)
                    }
                    HStack(spacing: 6) {
                        ForEach(0..<RainCatchGame.maxMissed, id: \.self) { i in
                            Image(systemName: i < (RainCatchGame.maxMissed - game.missed) ? "heart.fill" : "heart")
                                .foregroundStyle(.pink)
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
        }
    }
}

private struct DropView: View {
    let drop: Raindrop
    let canvas: CGSize

    var body: some View {
        Image(systemName: "drop.fill")
            .font(.system(size: drop.size))
            .foregroundStyle(drop.isGolden ? Color.yellow : Color.cyan)
            .shadow(
                color: drop.isGolden ? Color.yellow.opacity(0.7) : Color.black.opacity(0.25),
                radius: drop.isGolden ? 10 : 4
            )
            .position(x: drop.x * canvas.width, y: drop.y * canvas.height)
            .allowsHitTesting(true)
    }
}

private struct GameOverScreen: View {
    let score: Int
    let highScore: Int
    let isNewRecord: Bool
    let onRestart: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Text("게임 종료")
                .font(.system(size: 48, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            if isNewRecord {
                Label("신기록!", systemImage: "sparkles")
                    .font(.title3.bold())
                    .foregroundStyle(.yellow)
            }

            VStack(spacing: 4) {
                Text("점수")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.8))
                Text("\(score)")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }

            Label("최고 점수 \(highScore)", systemImage: "trophy.fill")
                .font(.headline)
                .foregroundStyle(.yellow)

            Button(action: onRestart) {
                Text("다시 시작")
                    .font(.title3.bold())
                    .padding(.horizontal, 36)
                    .padding(.vertical, 12)
                    .background(.white)
                    .foregroundStyle(Color(red: 0.10, green: 0.18, blue: 0.38))
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
            }
            .padding(.top, 8)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
