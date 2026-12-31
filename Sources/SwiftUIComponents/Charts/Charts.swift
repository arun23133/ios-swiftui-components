import SwiftUI

public struct ChartPoint: Identifiable, Equatable {
    public let id = UUID(); public let label: String; public let value: Double
    public init(label: String, value: Double) { self.label = label; self.value = value }
}

/// Lightweight bar chart built with shapes only — no third-party dependency.
/// Values are normalised to the maximum; negative values are clamped to zero.
public struct BarChartView: View {
    public let points: [ChartPoint]; public var color: Color = AppTheme.primary
    public init(points: [ChartPoint], color: Color = AppTheme.primary) { self.points = points; self.color = color }
    private func clean(_ v: Double) -> Double { v.isFinite ? max(v, 0) : 0 }
    private var maxValue: Double { max(points.map { clean($0.value) }.max() ?? 1, 1) }
    public var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(points) { point in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 6).fill(color)
                        .frame(height: max(4, 140 * clean(point.value) / maxValue))
                    Text(point.label).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }.frame(maxWidth: .infinity)
            }
        }
        .frame(height: 170, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bar chart: " + points.map { "\($0.label) \(clean($0.value))" }.joined(separator: ", "))
    }
}

public struct LineChartView: View {
    public let values: [Double]; public var color: Color = AppTheme.accent
    public init(values: [Double], color: Color = AppTheme.accent) { self.values = values; self.color = color }
    public var body: some View {
        GeometryReader { geo in
            let finite = values.filter(\.isFinite)
            let maxV = max(finite.max() ?? 1, 1); let minV = min(finite.min() ?? 0, 0)
            let range = max(maxV - minV, 1)
            Path { path in
                guard values.count > 1 else { return }
                for (i, raw) in values.enumerated() {
                    let v = raw.isFinite ? raw : minV
                    let x = geo.size.width * CGFloat(i) / CGFloat(values.count - 1)
                    let y = geo.size.height * (1 - CGFloat((v - minV) / range))
                    if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
            }.stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        }.frame(height: 140)
    }
}

public struct DonutChartView: View {
    public let segments: [ChartPoint]
    public let colors: [Color] = [AppTheme.primary, AppTheme.accent, AppTheme.success, Color.purple, Color.teal]
    public init(segments: [ChartPoint]) { self.segments = segments }
    private func clean(_ v: Double) -> Double { v.isFinite ? max(v, 0) : 0 }
    private var total: Double {
        let sum = segments.map { clean($0.value) }.reduce(0, +)
        return sum > 0 ? sum : 1
    }
    public var body: some View {
        ZStack {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                let start = segments.prefix(index).map { clean($0.value) }.reduce(0, +) / total
                Circle().trim(from: start, to: start + clean(segment.value) / total)
                    .stroke(colors[index % colors.count], style: StrokeStyle(lineWidth: 22, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
            }
        }.frame(width: 160, height: 160).padding(12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Donut chart: " + segments.map {
            "\($0.label) \(Int((clean($0.value) / total * 100).rounded())) percent"
        }.joined(separator: ", "))
    }
}
