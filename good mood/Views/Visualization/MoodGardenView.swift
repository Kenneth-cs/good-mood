//
//  MoodGardenView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情花园视图 - 每天的心情是一朵花
struct MoodGardenView: View {
    @EnvironmentObject var dataService: DataService
    @State private var selectedRecord: MoodRecord?
    
    // 7列网格布局
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 7)
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 标题
                VStack(spacing: 8) {
                    Text("🌸")
                        .font(.system(size: 50))
                    
                    Text("心情花园")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("每一天都是一朵独特的花")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 16)
                
                // 统计信息
                if !dataService.records.isEmpty {
                    HStack(spacing: 24) {
                        StatItem(
                            icon: "calendar",
                            value: "\(dataService.records.count)",
                            label: "已记录"
                        )
                        
                        StatItem(
                            icon: "flame.fill",
                            value: "\(dataService.calculateStreak())",
                            label: "连续天数"
                        )
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                // 花园网格
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(getLast90Days(), id: \.self) { date in
                        if let record = dataService.getRecord(for: date) {
                            // 有记录的日期 - 显示花朵
                            FlowerView(
                                moodLevel: record.moodLevel,
                                size: CGFloat.random(in: 38...45)
                            )
                            .onTapGesture {
                                HapticHelper.impact(.light)
                                selectedRecord = record
                            }
                        } else {
                            // 无记录的日期 - 占位符
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: "leaf")
                                        .font(.caption2)
                                        .foregroundColor(.secondary.opacity(0.5))
                                )
                        }
                    }
                }
                .padding(.horizontal)
                
                // 底部提示
                if dataService.records.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "seedling")
                            .font(.system(size: 40))
                            .foregroundColor(.green.opacity(0.6))
                        
                        Text("花园还是空的")
                            .font(.headline)
                        
                        Text("记录你的第一个心情，\n让花园绽放吧！")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                }
                
                Spacer(minLength: 20)
            }
        }
        .sheet(item: $selectedRecord) { record in
            RecordDetailSheet(record: record)
        }
    }
    
    // MARK: - Helper Methods
    
    /// 获取最近90天的日期数组
    private func getLast90Days() -> [Date] {
        return DateHelper.getLastNDays(90)
    }
}

/// 统计项组件
struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    MoodGardenView()
        .environmentObject(DataService.shared)
}

