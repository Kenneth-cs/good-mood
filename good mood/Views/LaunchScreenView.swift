//
//  LaunchScreenView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 启动屏幕视图
struct LaunchScreenView: View {
    @State private var isAnimating = false
    @State private var opacity = 0.0
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#FFE5EC"),
                    Color(hex: "#FFF0F5")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Logo区域 - 花朵图标
                ZStack {
                    // 花瓣
                    ForEach(0..<5) { i in
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#FF6B9D"), Color(hex: "#FFB6C1")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 40, height: 40)
                            .offset(x: 15)
                            .rotationEffect(.degrees(Double(i) * 72))
                            .scaleEffect(isAnimating ? 1.0 : 0.5)
                            .opacity(isAnimating ? 1 : 0)
                            .animation(
                                .spring(response: 0.6, dampingFraction: 0.6)
                                .delay(Double(i) * 0.1),
                                value: isAnimating
                            )
                    }
                    
                    // 花心
                    Circle()
                        .fill(Color(hex: "#FFD93D"))
                        .frame(width: 30, height: 30)
                        .scaleEffect(isAnimating ? 1.0 : 0.3)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3), value: isAnimating)
                }
                .frame(width: 80, height: 80)
                
                // App名称
                Text("心情花园")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#FF6B9D"))
                    .opacity(opacity)
                
                // Slogan
                Text("用心记录每一天 🌸")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation {
                isAnimating = true
            }
            withAnimation(.easeIn(duration: 0.8).delay(0.5)) {
                opacity = 1.0
            }
        }
    }
}

#Preview {
    LaunchScreenView()
}

