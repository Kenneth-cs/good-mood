//
//  MonthlyTrendCard.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 本月趋势卡片
struct MonthlyTrendCard: View {
    let weeklyAverages: [Double]
    let average: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack {
                Text("📈 本月趋势")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("月平均")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text(String(format: "%.1f", average))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
            
            // 柱状图
            if !weeklyAverages.isEmpty {
                VStack(spacing: 12) {
                    // 图表区域
                    GeometryReader { geometry in
                        HStack(alignment: .bottom, spacing: 12) {
                            ForEach(Array(weeklyAverages.enumerated()), id: \.offset) { index, avg in
                                VStack(spacing: 8) {
                                    // 柱子
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    colorForAverage(avg),
                                                    colorForAverage(avg).opacity(0.7)
                                                ],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(height: max(20, geometry.size.height * CGFloat(avg) / 5))
                                    
                                    // 周标签
                                    Text("W\(index + 1)")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .frame(height: 150)
                    
                    // 图例
                    HStack(spacing: 16) {
                        ForEach(1...5, id: \.self) { level in
                            if let moodLevel = MoodLevel(rawValue: level) {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(moodLevel.color)
                                        .frame(width: 8, height: 8)
                                    
                                    Text(moodLevel.title)
                                        .font(.caption2)
                                }
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            } else {
                Text("本月还没有足够数据")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
    
    // MARK: - Helper Methods
    
    private func colorForAverage(_ avg: Double) -> Color {
        switch avg {
        case 0: return Color(.systemGray4)
        case 0..<2: return MoodLevel.terrible.color
        case 2..<3: return MoodLevel.bad.color
        case 3..<4: return MoodLevel.neutral.color
        case 4..<4.5: return MoodLevel.good.color
        default: return MoodLevel.excellent.color
        }
    }
}

#Preview {
    MonthlyTrendCard(
        weeklyAverages: [3.5, 4.0, 4.2, 3.8],
        average: 3.9
    )
    .padding()
}

