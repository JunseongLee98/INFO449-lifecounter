import SwiftUI

struct ContentView: View {
    @State private var player1Life = 20
    @State private var player2Life = 20

    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height

            VStack(spacing: 12) {
                if isLandscape {
                    HStack(spacing: 12) {
                        PlayerPanelView(
                            name: "Player 1",
                            lifeTotal: player1Life,
                            onChange: { delta in
                                player1Life += delta
                            }
                        )

                        PlayerPanelView(
                            name: "Player 2",
                            lifeTotal: player2Life,
                            onChange: { delta in
                                player2Life += delta
                            }
                        )
                    }
                } else {
                    VStack(spacing: 12) {
                        PlayerPanelView(
                            name: "Player 1",
                            lifeTotal: player1Life,
                            onChange: { delta in
                                player1Life += delta
                            }
                        )

                        PlayerPanelView(
                            name: "Player 2",
                            lifeTotal: player2Life,
                            onChange: { delta in
                                player2Life += delta
                            }
                        )
                    }
                }

                if let message = loserMessage {
                    Text(message)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.red)
                        .padding(.bottom, 8)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(UIColor.systemBackground))
        }
    }

    private var loserMessage: String? {
        let player1Lost = player1Life <= 0
        let player2Lost = player2Life <= 0

        if player1Lost && player2Lost {
            return "Player 1 and Player 2 LOSE!"
        }
        if player1Lost {
            return "Player 1 LOSES!"
        }
        if player2Lost {
            return "Player 2 LOSES!"
        }
        return nil
    }
}

private struct PlayerPanelView: View {
    let name: String
    let lifeTotal: Int
    let onChange: (Int) -> Void

    var body: some View {
        GeometryReader { geometry in
            let minDimension = min(geometry.size.width, geometry.size.height)
            let nameFontSize = max(16, minDimension * 0.12)
            let lifeFontSize = max(32, minDimension * 0.24)
            let buttonFontSize = max(16, minDimension * 0.1)

            VStack(spacing: 12) {
                Text(name)
                    .font(.system(size: nameFontSize, weight: .semibold))
                    .foregroundColor(.primary)

                Text("\(lifeTotal)")
                    .font(.system(size: lifeFontSize, weight: .bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        LifeButton(title: "+", fontSize: buttonFontSize) {
                            onChange(1)
                        }
                        LifeButton(title: "-", fontSize: buttonFontSize) {
                            onChange(-1)
                        }
                    }
                    HStack(spacing: 10) {
                        LifeButton(title: "+5", fontSize: buttonFontSize) {
                            onChange(5)
                        }
                        LifeButton(title: "-5", fontSize: buttonFontSize) {
                            onChange(-5)
                        }
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(UIColor.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

private struct LifeButton: View {
    let title: String
    let fontSize: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: fontSize, weight: .bold))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color(UIColor.systemBlue))
    }
}
