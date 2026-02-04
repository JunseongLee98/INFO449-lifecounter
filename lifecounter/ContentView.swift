import SwiftUI

struct ContentView: View {
    @State private var players: [Player] = Player.defaultPlayers()
    @State private var history: [String] = []
    @State private var gameStarted = false
    @State private var showGameOver = false
    @State private var editingPlayerID: UUID?
    @State private var nameDraft = ""

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let isLandscape = geometry.size.width > geometry.size.height

                VStack(spacing: 12) {
                    headerView

                    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach($players) { $player in
                            PlayerPanelView(
                                name: player.name,
                                lifeTotal: player.life,
                                changeAmount: $player.changeAmount,
                                onChange: { delta in
                                    applyChange(playerID: player.id, delta: delta)
                                },
                                onEditName: {
                                    startEditingName(for: player)
                                }
                            )
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: isLandscape ? .center : .top)
                }
                .padding(12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(UIColor.systemBackground))
            }
            .navigationTitle("Life Counter")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Game over!", isPresented: $showGameOver) {
                Button("OK") {
                    resetGame()
                }
            } message: {
                Text("Only one player remains.")
            }
            .alert("Edit Player Name", isPresented: isEditingNameBinding) {
                TextField("Player name", text: $nameDraft)
                Button("Save") {
                    saveEditedName()
                }
                Button("Cancel", role: .cancel) {
                    editingPlayerID = nil
                }
            } message: {
                Text("Enter a new name for this player.")
            }
        }
    }

    private var headerView: some View {
        HStack(spacing: 12) {
            Button("Add Player") {
                addPlayer()
            }
            .buttonStyle(.borderedProminent)
            .disabled(addPlayerDisabled)

            NavigationLink("History") {
                HistoryView(history: history)
            }
            .buttonStyle(.bordered)

            Spacer()

            Button("Reset") {
                resetGame()
            }
            .buttonStyle(.bordered)
        }
    }

    private var addPlayerDisabled: Bool {
        gameStarted || players.count >= 8
    }

    private var isEditingNameBinding: Binding<Bool> {
        Binding(
            get: { editingPlayerID != nil },
            set: { isPresented in
                if !isPresented {
                    editingPlayerID = nil
                }
            }
        )
    }

    private func addPlayer() {
        guard players.count < 8 else { return }
        let newIndex = players.count + 1
        players.append(Player(name: "Player \(newIndex)", life: 20, changeAmount: 5))
    }

    private func applyChange(playerID: UUID, delta: Int) {
        guard let index = players.firstIndex(where: { $0.id == playerID }) else { return }
        players[index].life += delta
        gameStarted = true
        recordHistory(for: players[index], delta: delta)
        checkGameOver()
    }

    private func recordHistory(for player: Player, delta: Int) {
        let action = delta < 0 ? "lost" : "gained"
        let amount = abs(delta)
        let amountText = amount == 1 ? "one life" : "\(amount) lives"
        history.append("\(player.name) \(action) \(amountText).")
    }

    private func checkGameOver() {
        guard players.count >= 2 else { return }
        let remaining = players.filter { $0.life >= 0 }.count
        if remaining <= 1 {
            showGameOver = true
        }
    }

    private func resetGame() {
        players = Player.defaultPlayers()
        history.removeAll()
        gameStarted = false
        showGameOver = false
    }

    private func startEditingName(for player: Player) {
        editingPlayerID = player.id
        nameDraft = player.name
    }

    private func saveEditedName() {
        guard let editingPlayerID else { return }
        let trimmed = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let index = players.firstIndex(where: { $0.id == editingPlayerID }) else { return }
        if trimmed.isEmpty {
            players[index].name = "Player \(index + 1)"
        } else {
            players[index].name = trimmed
        }
        self.editingPlayerID = nil
    }
}

private struct Player: Identifiable {
    let id: UUID
    var name: String
    var life: Int
    var changeAmount: Int

    init(id: UUID = UUID(), name: String, life: Int, changeAmount: Int) {
        self.id = id
        self.name = name
        self.life = life
        self.changeAmount = changeAmount
    }

    static func defaultPlayers() -> [Player] {
        (1...4).map { index in
            Player(name: "Player \(index)", life: 20, changeAmount: 5)
        }
    }
}

private struct PlayerPanelView: View {
    let name: String
    let lifeTotal: Int
    @Binding var changeAmount: Int
    let onChange: (Int) -> Void
    let onEditName: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let minDimension = min(geometry.size.width, geometry.size.height)
            let nameFontSize = max(16, minDimension * 0.12)
            let lifeFontSize = max(32, minDimension * 0.24)
            let buttonFontSize = max(16, minDimension * 0.1)

            VStack(spacing: 12) {
                Button(action: onEditName) {
                    Text(name)
                        .font(.system(size: nameFontSize, weight: .semibold))
                        .foregroundColor(.primary)
                }
                .buttonStyle(.plain)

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
                        LifeButton(title: "-", fontSize: buttonFontSize) {
                            onChange(-normalizedAmount)
                        }
                        TextField("5", value: $changeAmount, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .frame(minWidth: 60)
                            .textFieldStyle(.roundedBorder)
                        LifeButton(title: "+", fontSize: buttonFontSize) {
                            onChange(normalizedAmount)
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

    private var normalizedAmount: Int {
        max(1, changeAmount)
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

private struct HistoryView: View {
    let history: [String]

    var body: some View {
        List {
            if history.isEmpty {
                Text("No history yet.")
                    .foregroundColor(.secondary)
            } else {
                ForEach(history.indices, id: \.self) { index in
                    Text(history[index])
                }
            }
        }
        .navigationTitle("History")
    }
}
