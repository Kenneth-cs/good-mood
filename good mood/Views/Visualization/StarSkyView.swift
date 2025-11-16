//
//  StarSkyView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情星空视图 - 每天的心情是一颗星星
struct StarSkyView: View {
    @EnvironmentObject var dataService: DataService
    @State private var selectedRecord: MoodRecord?
    @State private var offset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景渐变
                LinearGradient(
                    colors: [
                        Color(hex: "#0a0e27"),
                        Color(hex: "#1a1a3e"),
                        Color(hex: "#2a1a4e")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // 标题和提示
                VStack {
                    VStack(spacing: 8) {
                        Text("⭐")
                            .font(.system(size: 50))
                        
                        Text("心情星空")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("每颗星星都是一次记录")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.top, 32)
                    
                    Spacer()
                }
                
                // 星星层
                if !dataService.records.isEmpty {
                    ForEach(dataService.records.prefix(180)) { record in
                        StarView(
                            moodLevel: record.moodLevel,
                            position: generatePosition(for: record, in: geometry.size)
                        )
                        .onTapGesture {
                            HapticHelper.impact(.light)
                            selectedRecord = record
                        }
                    }
                    .offset(y: offset)
                } else {
                    // 空状态
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow.opacity(0.6))
                        
                        Text("星空还是空的")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("开始记录心情，\n点亮你的星空！")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .onAppear {
                // 启动漂浮动画
                withAnimation(
                    Animation.linear(duration: 20)
                        .repeatForever(autoreverses: true)
                ) {
                    offset = 10
                }
            }
        }
        .sheet(item: $selectedRecord) { record in
            RecordDetailSheet(record: record)
        }
    }
    
    // MARK: - Helper Methods
    
    /// 生成星星位置（基于日期的伪随机，确保位置固定）
    private func generatePosition(for record: MoodRecord, in size: CGSize) -> CGPoint {
        let seed = record.date.timeIntervalSince1970
        let x = CGFloat(sin(seed) * Double(size.width / 2)) + size.width / 2
        let y = CGFloat(cos(seed) * Double(size.height / 2)) + size.height / 2
        return CGPoint(
            x: max(40, min(x, size.width - 40)),
            y: max(100, min(y, size.height - 100))
        )
    }
}

/// 星星组件
struct StarView: View {
    let moodLevel: MoodLevel
    let position: CGPoint
    
    var size: CGFloat {
        CGFloat(moodLevel.rawValue) * 6 + 12
    }
    
    var body: some View {
        ZStack {
            // 光晕
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            moodLevel.color.opacity(0.6),
                            moodLevel.color.opacity(0.2),
                            moodLevel.color.opacity(0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 1.5
                    )
                )
                .frame(width: size * 3, height: size * 3)
            
            // 星星本体
            Circle()
                .fill(moodLevel.color)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                )
        }
        .position(position)
    }
}

#Preview {
    StarSkyView()
        .environmentObject(DataService.shared)
}

