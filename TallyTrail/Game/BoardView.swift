import SwiftUI
import TallyTrailCore

/// Tile geometry for a board drawn in a given size.
struct BoardLayout {
    let rows: Int
    let columns: Int
    let tile: CGFloat
    let spacing: CGFloat

    init(size: CGSize, rows: Int, columns: Int) {
        self.rows = rows
        self.columns = columns
        let gapRatio: CGFloat = 0.12
        let unit = min(
            size.width / (CGFloat(columns) + gapRatio * CGFloat(columns - 1)),
            size.height / (CGFloat(rows) + gapRatio * CGFloat(rows - 1))
        )
        tile = max(unit, 1)
        spacing = tile * gapRatio
    }

    func center(of position: Position) -> CGPoint {
        CGPoint(
            x: CGFloat(position.column) * (tile + spacing) + tile / 2,
            y: CGFloat(position.row) * (tile + spacing) + tile / 2
        )
    }

    /// The tile under a point. The outer edge of each tile does not count, so
    /// a finger cutting a corner does not pick up the diagonal neighbour.
    func cell(at point: CGPoint) -> Position? {
        let step = tile + spacing
        let column = Int((point.x / step).rounded(.down))
        let row = Int((point.y / step).rounded(.down))
        guard row >= 0, row < rows, column >= 0, column < columns else { return nil }
        let position = Position(row: row, column: column)
        let middle = center(of: position)
        let reach = tile * 0.4
        guard abs(point.x - middle.x) <= reach, abs(point.y - middle.y) <= reach else { return nil }
        return position
    }
}

struct BoardView: View {
    @ObservedObject var model: GameViewModel

    var body: some View {
        GeometryReader { proxy in
            let layout = BoardLayout(size: proxy.size, rows: model.board.rows, columns: model.board.columns)
            ZStack(alignment: .topLeading) {
                PathLine(points: model.path.map(layout.center(of:)))
                    .stroke(
                        Color.accentColor,
                        style: StrokeStyle(lineWidth: layout.tile * 0.34, lineCap: .round, lineJoin: .round)
                    )
                    .accessibilityHidden(true)

                ForEach(model.board.allPositions, id: \.self) { position in
                    tile(at: position, layout: layout)
                }

                // A hinted path: dashed line plus a ring on each of its tiles.
                PathLine(points: model.hintPath.map(layout.center(of:)))
                    .stroke(
                        Color.primary,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [2, 9])
                    )
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                if let last = model.path.last, let sum = model.runningSum {
                    SumBubble(sum: sum, matches: model.matchingTargetIndex != nil)
                        .position(bubblePosition(above: last, layout: layout))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("board-\(model.puzzle.key)")
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { model.touch(at: layout.cell(at: $0.location)) }
                    .onEnded { _ in model.touchEnded() }
            )
        }
        .aspectRatio(CGFloat(model.board.columns) / CGFloat(model.board.rows), contentMode: .fit)
    }

    /// Above the last tile so the finger does not cover it; in the top row,
    /// where that would leave the board, further up still clears the finger.
    private func bubblePosition(above position: Position, layout: BoardLayout) -> CGPoint {
        let center = layout.center(of: position)
        return CGPoint(x: center.x, y: center.y - layout.tile * 0.95)
    }

    private func tile(at position: Position, layout: BoardLayout) -> some View {
        let digit = model.board.digit(at: position)
        let isCleared = model.session.isCleared(position)
        let isSelected = model.path.contains(position)
        let isHinted = model.hintPath.contains(position)
        return TileView(digit: digit, isSelected: isSelected, isHinted: isHinted, isCleared: isCleared, size: layout.tile)
            .frame(width: layout.tile, height: layout.tile)
            .position(layout.center(of: position))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                String(localized: "\(digit), row \(position.row + 1), column \(position.column + 1)")
            )
            .accessibilityValue(
                isSelected ? String(localized: "Selected") : (isHinted ? String(localized: "Hint") : "")
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { model.activate(position) }
            .accessibilityIdentifier("tile-\(position.row)-\(position.column)")
            .accessibilityHidden(isCleared)
    }
}

struct TileView: View {
    let digit: Int
    let isSelected: Bool
    var isHinted = false
    let isCleared: Bool
    let size: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
        shape
            .fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .overlay {
                // Selection is shown by an outline as well as by colour.
                shape.strokeBorder(Color.primary, lineWidth: isSelected ? max(size * 0.05, 2) : 0)
            }
            .overlay {
                if isHinted, !isSelected {
                    shape.strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: max(size * 0.06, 3), dash: [6, 5]))
                }
            }
            .overlay {
                Text(verbatim: String(digit))
                    .font(.system(size: size * 0.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
            }
            .scaleEffect(isCleared ? 0.2 : (isSelected ? 1.05 : 1))
            .opacity(isCleared ? 0 : 1)
            .animation(.easeOut(duration: 0.12), value: isSelected)
    }
}

/// The running sum, shown next to the path so it stays visible while a
/// finger covers the tiles.
struct SumBubble: View {
    let sum: Int
    let matches: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(verbatim: String(sum))
                .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
            if matches {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
            }
        }
        .foregroundStyle(Color(.systemBackground))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.primary, in: Capsule())
    }
}

struct PathLine: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        return path
    }
}
