//
//  RainbowView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 情绪彩虹视图 - 将心情按时间顺序拼成彩色条带
struct RainbowView: View {
    @EnvironmentObject var dataService: DataService
    @State private var selectedRecord: MoodRecord?
    
    var body: some View {
        VStack(spacing: 16) {
            // 标题
            VStack(spacing: 8) {
                Text("🌈")
                    .font(.system(size: 50))
                
                Text("情绪彩虹")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("心情的色彩流动")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 16)
            
            Spacer()
            
            // 彩虹条带
            if !dataService.records.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 2) {
                        ForEach(getLast180Days(), id: \.self) { date in
                            if let record = dataService.getRecord(for: date) {
                                RectangleBlock(color: record.moodLevel.color)
                                    .onTapGesture {
                                        HapticHelper.impact(.light)
                                        selectedRecord = record
                                    }
                            } else {
                                RectangleBlock(color: Color(.systemGray5))
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: 120)
                
                // 时间轴标签
                HStack {
                    Text("180天前")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("今天")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 24)
                
                // 图例
                VStack(alignment: .leading, spacing: 12) {
                    Text("心情图例")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ],
                        spacing: 12
                    ) {
                        ForEach(MoodLevel.allCases) { level in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(level.color)
                                    .frame(width: 20, height: 20)
                                
                                Text("\(level.emoji) \(level.title)")
                                    .font(.caption)
                                
                                Spacer()
                            }
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                .padding(.horizontal)
                .padding(.top, 24)
                
            } else {
                // 空状态
                VStack(spacing: 12) {
                    Image(systemName: "cloud.rainbow")
                        .font(.system(size: 40))
                        .foregroundColor(.purple.opacity(0.6))
                    
                    Text("还没有彩虹")
                        .font(.headline)
                    
                    Text("开始记录心情，\n绘制你的情绪彩虹！")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            Spacer()
        }
        .sheet(item: $selectedRecord) { record in
            RecordDetailSheet(record: record)
        }
    }
    
    // MARK: - Helper Methods
    
    /// 获取最近180天的日期数组
    private func getLast180Days() -> [Date] {
        return DateHelper.getLastNDays(180)
    }
}

/// 彩虹色块组件
struct RectangleBlock: View {
    let color: Color
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: 6, height: 80)
    }
}

#Preview {
    RainbowView()
        .environmentObject(DataService.shared)
}

