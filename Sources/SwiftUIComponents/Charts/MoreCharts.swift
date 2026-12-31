import SwiftUI

/// Tiny inline trend line for cards and list rows.
public struct SparklineView: View {
    public let values: [Double]
    public var color: Color = AppTheme.success
    public var showsArea: Bool = true
    public init(values: [Double], color: Color = AppTheme.success, showsArea: Bool = true) {
        self.values = values; self.color = color; self.showsArea = showsArea
    }
    public var body: some View {
        GeometryReader { geo in
            let points = Self.points(values: values, size: geo.size)
            ZStack {
                if showsArea, points.count > 1 {
                    Path { path in
                        path.move(to: CGPoint(x: points[0].x, y: geo.size.height))
                        points.forEach { path.addLine(to: $0) }
                        path.addLine(to: CGPoint(x: points[points.count - 1].x, y: geo.size.height))
                        path.closeSubpath()
                    }
                    .fill(color.opacity(0.15))
                }
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    points.dropFirst().forEach { path.addLine(to: $0) }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(height: 44)
        .accessibilityLabel("Trend chart")
    }
    static func points(values: [Double], size: CGSize) -> [CGPoint] {
        guard values.count > 1 else { return [] }
        let finite = values.filter(\.isFinite)
        let maxV = finite.max() ?? 1
        let minV = finite.min() ?? 0
        let range = max(maxV - minV, 1)
        return values.enumerated().map { index, raw in
            let value = raw.isFinite ? raw : minV
            return CGPoint(x: size.width * CGFloat(index) / CGFloat(values.count - 1),
                    y: size.height * (1 - CGFloat((value - minV) / range)))
        }
    }
}

/// Labelled horizontal progress bar (budget used, goal progress).
public struct ProgressBarRow: View {
    public let label: String
    public let valueText: String
    public let fraction: Double // 0...1, clamped
    public var color: Color = AppTheme.primary
    public init(label: String, valueText: String, fraction: Double, color: Color = AppTheme.primary) {
        self.label = label; self.valueText = valueText
        self.fraction = fraction.isFinite ? min(max(fraction, 0), 1) : 0; self.color = color
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label).font(.subheadline)
                Spacer()
                Text(valueText).font(.subheadline.weight(.semibold))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.15))
                    Capsule().fill(color).frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(valueText), \(Int((fraction * 100).rounded())) percent")
    }
}

/// Horizontal bar list for category breakdowns, sorted by the caller.
public struct HorizontalBarChart: View {
    public let points: [ChartPoint]
    public var color: Color = AppTheme.accent
    public var valueFormatter: (Double) -> String = { $0.asINR }
    public init(points: [ChartPoint], color: Color = AppTheme.accent,
                valueFormatter: @escaping (Double) -> String = { $0.asINR }) {
        self.points = points; self.color = color; self.valueFormatter = valueFormatter
    }
    private var maxValue: Double {
        max(points.map { $0.value.isFinite ? max($0.value, 0) : 0 }.max() ?? 1, 1)
    }
    public var body: some View {
        VStack(spacing: 14) {
            ForEach(points) { point in
                ProgressBarRow(label: point.label,
                               valueText: valueFormatter(point.value),
                               fraction: (point.value.isFinite ? max(point.value, 0) : 0) / maxValue,
                               color: color)
            }
        }
    }
}

/// Colour-dot legend matching `DonutChartView` segment order.
public struct ChartLegend: View {
    public let segments: [ChartPoint]
    public let colors: [Color]
    public init(segments: [ChartPoint],
                colors: [Color] = [AppTheme.primary, AppTheme.accent, AppTheme.success, .purple, .teal]) {
        self.segments = segments
        self.colors = colors.isEmpty ? [AppTheme.primary] : colors // modulo-by-zero guard
    }
    private var total: Double {
        let sum = segments.map { $0.value.isFinite ? max($0.value, 0) : 0 }.reduce(0, +)
        return sum > 0 ? sum : 1
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                HStack(spacing: 8) {
                    Circle().fill(colors[index % colors.count]).frame(width: 10, height: 10)
                    Text(segment.label).font(.subheadline)
                    Spacer()
                    Text("\(Int(((segment.value.isFinite ? max(segment.value, 0) : 0) / total * 100).rounded()))%")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
        }
    }
}
