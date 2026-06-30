import SwiftUI
import Playgrounds

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    private let holeCount = 9
    private let gameDuration = 30
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
    
    @State private var score = 0
    @State private var timeRemaining = 30
    @State private var activeHole: Int?
    @State private var isPlaying = false
    @State private var gameTask: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.78, green: 0.92, blue: 1.0), Color(red: 0.96, green: 0.99, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 22) {
                header
                
                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(0..<holeCount, id: \.self) { index in
                        FoxHoleView(isActive: activeHole == index)
                            .onTapGesture {
                                hitHole(index)
                            }
                    }
                }
                .padding(.horizontal, 22)
                
                Button(action: startGame) {
                    Label(isPlaying ? "重新開始" : "開始遊戲", systemImage: isPlaying ? "arrow.clockwise" : "play.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.13, green: 0.42, blue: 0.64), in: RoundedRectangle(cornerRadius: 8))
                }
                .padding(.horizontal, 32)
            }
            .padding(.vertical, 28)
        }
        .onDisappear {
            gameTask?.cancel()
        }
    }
    
    private var header: some View {
        VStack(spacing: 14) {
            Text("北極狐打地鼠")
                .font(.largeTitle.bold())
                .foregroundStyle(Color(red: 0.08, green: 0.24, blue: 0.36))
            
            HStack(spacing: 14) {
                ScoreCard(title: "分數", value: score, systemImage: "star.fill")
                ScoreCard(title: "時間", value: timeRemaining, systemImage: "timer")
            }
        }
        .padding(.horizontal, 20)
    }
    
    private func startGame() {
        gameTask?.cancel()
        score = 0
        timeRemaining = gameDuration
        isPlaying = true
        activeHole = Int.random(in: 0..<holeCount)
        
        gameTask = Task {
            while !Task.isCancelled && timeRemaining > 0 {
                try? await Task.sleep(for: .milliseconds(700))
                
                await MainActor.run {
                    guard isPlaying else { return }
                    timeRemaining -= 1
                    
                    if timeRemaining == 0 {
                        endGame()
                    } else {
                        activeHole = Int.random(in: 0..<holeCount)
                    }
                }
            }
        }
    }
    
    private func hitHole(_ index: Int) {
        guard isPlaying, activeHole == index else { return }
        score += 1
        activeHole = nil
    }
    
    private func endGame() {
        isPlaying = false
        activeHole = nil
        gameTask?.cancel()
    }
}

struct ScoreCard: View {
    let title: String
    let value: Int
    let systemImage: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(Color(red: 0.96, green: 0.72, blue: 0.18))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(value)")
                    .font(.title3.bold())
                    .foregroundStyle(Color(red: 0.08, green: 0.24, blue: 0.36))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(.white.opacity(0.9), lineWidth: 1)
        )
    }
}

struct FoxHoleView: View {
    let isActive: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.18, green: 0.25, blue: 0.30), Color(red: 0.44, green: 0.55, blue: 0.60)],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .frame(height: 42)
                .shadow(color: .black.opacity(0.20), radius: 7, y: 4)
                .offset(y: 10)
            
            ArcticFoxView()
                .frame(width: 78, height: 88)
                .offset(y: isActive ? -10 : 54)
                .opacity(isActive ? 1 : 0)
                .scaleEffect(isActive ? 1 : 0.82, anchor: .bottom)
                .animation(.spring(response: 0.26, dampingFraction: 0.68), value: isActive)
        }
        .frame(height: 112)
        .contentShape(Rectangle())
    }
}

struct ArcticFoxView: View {
    var body: some View {
        Image("fox")
            .resizable()
            .scaledToFit()
            .shadow(color: Color(red: 0.42, green: 0.62, blue: 0.74).opacity(0.35), radius: 8, y: 4)
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
