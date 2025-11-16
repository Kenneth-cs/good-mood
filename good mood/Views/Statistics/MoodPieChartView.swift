//
//  MoodPieChartView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情饼图视图（简化版）
struct MoodPieChartView: View {
    let stats: [MoodLevel: Int]
    
    var sortedData: [(MoodLevel, Int)] {
        stats.sorted { $0.value > $1.value }
    }
    
    var total: Int {
        stats.values.reduce(0, +)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // 饼图（使用条形图简化展示）
            VStack(spacing: 12) {
                ForEach(sortedData, id: \.0) { mood, count in
                    HStack(spacing: 12) {
                        // 表情
                        Text(mood.emoji)
                            .font(.title3)
                        
                        // 心情名称
                        Text(mood.title)
                            .font(.subheadline)
                            .frame(width: 60, alignment: .leading)
                        
                        // 进度条
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                // 背景
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(.systemGray5))
                                    .frame(height: 24)
                                
                                // 填充
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(mood.color)
                                    .frame(
                                        width: geometry.size.width * CGFloat(count) / CGFloat(total),
                                        height: 24
                                    )
                            }
                        }
                        .frame(height: 24)
                        
                        // 数量和百分比
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(count)天")
                                .font(.caption)
                                .fontWeight(.semibold)
                            
                            Text(String(format: "%.0f%%", Double(count) / Double(total) * 100))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 50)
                    }
                }
            }
            
            // 总计
            HStack {
                Text("总计")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(total)天")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            .padding(.top, 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

#Preview {
    MoodPieChartView(stats: [
        .excellent: 3,
        .good: 2,
        .neutral: 1,
        .bad: 1,
        .terrible: 0
    ])
    .padding()
}

