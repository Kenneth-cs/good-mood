//
//  FlowerView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 花朵组件 - 用于心情花园
struct FlowerView: View {
    let moodLevel: MoodLevel
    let size: CGFloat
    
    var body: some View {
        ZStack {
            // 花瓣层（5片花瓣）
            ForEach(0..<5) { index in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                moodLevel.color.opacity(0.9),
                                moodLevel.color.opacity(0.6)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.3
                        )
                    )
                    .frame(width: size * 0.6, height: size * 0.6)
                    .offset(
                        x: size * 0.3 * cos(Double(index) * .pi * 2 / 5),
                        y: size * 0.3 * sin(Double(index) * .pi * 2 / 5)
                    )
            }
            
            // 花心
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            moodLevel.color,
                            moodLevel.color.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.45, height: size * 0.45)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                )
            
            // 表情符号
            Text(moodLevel.emoji)
                .font(.system(size: size * 0.25))
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 20) {
            ForEach(MoodLevel.allCases) { mood in
                FlowerView(moodLevel: mood, size: 60)
            }
        }
        
        // 不同大小的花朵
        HStack(spacing: 20) {
            FlowerView(moodLevel: .excellent, size: 40)
            FlowerView(moodLevel: .good, size: 50)
            FlowerView(moodLevel: .neutral, size: 60)
        }
    }
    .padding()
}

