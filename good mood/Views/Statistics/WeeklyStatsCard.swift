//
//  WeeklyStatsCard.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 本周统计卡片
struct WeeklyStatsCard: View {
    let stats: [MoodLevel: Int]
    let average: Double
    let trend: String
    
    var mostFrequentMood: MoodLevel? {
        stats.max(by: { $0.value < $1.value })?.key
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack {
                Text("📅 本周心情")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                // 趋势标签
                if !trend.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: trendIcon)
                            .font(.caption)
                        Text(trend)
                            .font(.caption)
                    }
                    .foregroundColor(trendColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(trendColor.opacity(0.1))
                    )
                }
            }
            
            // 统计卡片
            HStack(spacing: 20) {
                // 平均心情
                StatCard(
                    icon: "heart.fill",
                    value: String(format: "%.1f", average),
                    label: "平均心情",
                    color: .pink
                )
                
                Divider()
                
                // 最常见心情
                if let mostFrequent = mostFrequentMood {
                    VStack(spacing: 8) {
                        Text(mostFrequent.emoji)
                            .font(.system(size: 32))
                        
                        Text("最常见")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(mostFrequent.title)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 100)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
            )
            
            // 饼图
            if !stats.isEmpty {
                MoodPieChartView(stats: stats)
            } else {
                Text("本周还没有记录")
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
    
    // MARK: - Helper Properties
    
    private var trendIcon: String {
        switch trend {
        case "上升": return "arrow.up.right"
        case "下降": return "arrow.down.right"
        default: return "arrow.right"
        }
    }
    
    private var trendColor: Color {
        switch trend {
        case "上升": return .green
        case "下降": return .red
        default: return .orange
        }
    }
}

/// 统计卡片组件
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    WeeklyStatsCard(
        stats: [
            .excellent: 3,
            .good: 2,
            .neutral: 1
        ],
        average: 4.2,
        trend: "上升"
    )
    .padding()
}

