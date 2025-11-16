//
//  WaveLineView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 情绪波浪线视图 - 用平滑曲线展示心情起伏
struct WaveLineView: View {
    @EnvironmentObject var dataService: DataService
    @State private var selectedRecord: MoodRecord?
    
    var recentRecords: [MoodRecord] {
        let last30Days = DateHelper.getLastNDays(30)
        return last30Days.compactMap { date in
            dataService.getRecord(for: date)
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // 标题
            VStack(spacing: 8) {
                Text("📈")
                    .font(.system(size: 50))
                
                Text("情绪波浪")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("最近30天的心情曲线")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 16)
            
            if !recentRecords.isEmpty {
                // 波浪图
                GeometryReader { geometry in
                    ZStack(alignment: .topLeading) {
                        // 背景网格
                        GridBackground()
                        
                        // 波浪路径（填充）
                        WavePath(records: recentRecords, size: geometry.size, filled: true)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.blue.opacity(0.3),
                                        Color.purple.opacity(0.1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        
                        // 波浪路径（线条）
                        WavePath(records: recentRecords, size: geometry.size, filled: false)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.blue, Color.purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 3
                            )
                        
                        // 数据点
                        ForEach(Array(recentRecords.enumerated()), id: \.element.id) { index, record in
                            DataPoint(moodLevel: record.moodLevel)
                                .position(
                                    x: calculateX(index: index, total: recentRecords.count, width: geometry.size.width),
                                    y: calculateY(level: record.moodLevel.rawValue, height: geometry.size.height)
                                )
                                .onTapGesture {
                                    HapticHelper.impact(.light)
                                    selectedRecord = record
                                }
                        }
                    }
                }
                .frame(height: 250)
                .padding(.horizontal)
                
                // Y轴标签
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach([5, 4, 3, 2, 1], id: \.self) { level in
                            if let moodLevel = MoodLevel(rawValue: level) {
                                HStack(spacing: 4) {
                                    Text(moodLevel.emoji)
                                        .font(.caption2)
                                    Text(moodLevel.title)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                
                // 统计信息
                VStack(spacing: 12) {
                    HStack(spacing: 24) {
                        StatBox(
                            label: "平均心情",
                            value: String(format: "%.1f", calculateAverage()),
                            color: .blue
                        )
                        
                        StatBox(
                            label: "记录天数",
                            value: "\(recentRecords.count)",
                            color: .green
                        )
                        
                        StatBox(
                            label: "最佳心情",
                            value: bestMood(),
                            color: .orange
                        )
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                .padding(.horizontal)
                
            } else {
                // 空状态
                Spacer()
                
                VStack(spacing: 12) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 40))
                        .foregroundColor(.blue.opacity(0.6))
                    
                    Text("还没有数据")
                        .font(.headline)
                    
                    Text("开始记录心情，\n查看情绪曲线！")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
        }
        .sheet(item: $selectedRecord) { record in
            RecordDetailSheet(record: record)
        }
    }
    
    // MARK: - Helper Methods
    
    private func calculateX(index: Int, total: Int, width: CGFloat) -> CGFloat {
        guard total > 1 else { return width / 2 }
        return CGFloat(index) * width / CGFloat(total - 1)
    }
    
    private func calculateY(level: Int, height: CGFloat) -> CGFloat {
        return height - (CGFloat(level - 1) / 4 * height)
    }
    
    private func calculateAverage() -> Double {
        guard !recentRecords.isEmpty else { return 0 }
        let sum = recentRecords.reduce(0) { $0 + $1.moodLevel.rawValue }
        return Double(sum) / Double(recentRecords.count)
    }
    
    private func bestMood() -> String {
        guard let best = recentRecords.max(by: { $0.moodLevel.rawValue < $1.moodLevel.rawValue }) else {
            return "-"
        }
        return best.moodLevel.emoji
    }
}

/// 波浪路径
struct WavePath: Shape {
    let records: [MoodRecord]
    let size: CGSize
    let filled: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard !records.isEmpty else { return path }
        
        let stepX = size.width / CGFloat(records.count - 1)
        
        // 起点
        let startY = size.height - (CGFloat(records[0].moodLevel.rawValue - 1) / 4 * size.height)
        path.move(to: CGPoint(x: 0, y: startY))
        
        // 绘制曲线
        for (index, record) in records.enumerated() {
            let x = CGFloat(index) * stepX
            let y = size.height - (CGFloat(record.moodLevel.rawValue - 1) / 4 * size.height)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        // 如果需要填充，闭合路径
        if filled {
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.addLine(to: CGPoint(x: 0, y: size.height))
            path.closeSubpath()
        }
        
        return path
    }
}

/// 数据点
struct DataPoint: View {
    let moodLevel: MoodLevel
    
    var body: some View {
        Circle()
            .fill(moodLevel.color)
            .frame(width: 12, height: 12)
            .overlay(
                Circle()
                    .stroke(Color.white, lineWidth: 2)
            )
            .shadow(radius: 2)
    }
}

/// 网格背景
struct GridBackground: View {
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                // 横线（5条，对应5个心情等级）
                for i in 0..<5 {
                    let y = CGFloat(i) * geometry.size.height / 4
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                }
            }
            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        }
    }
}

/// 统计盒子
struct StatBox: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    WaveLineView()
        .environmentObject(DataService.shared)
}

