//
//  OnboardingView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 欢迎引导页
struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "heart.fill",
            title: "欢迎来到心情花园",
            description: "每天只需10秒，记录你的心情，发现生活的美好",
            color: Color(hex: "#FF6B9D")
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "趣味可视化",
            description: "4种风格的图形展示，让你的心情变成美丽的艺术品",
            color: Color(hex: "#A8E6CF")
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "数据洞察",
            description: "自动统计分析，帮你了解情绪规律，发现影响因素",
            color: Color(hex: "#FFD93D")
        ),
        OnboardingPage(
            icon: "bell.fill",
            title: "每日提醒",
            description: "设置每日提醒，养成记录习惯，见证自己的成长",
            color: Color(hex: "#7EA3CC")
        )
    ]
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [
                    pages[currentPage].color.opacity(0.1),
                    pages[currentPage].color.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut, value: currentPage)
            
            VStack {
                // 跳过按钮
                HStack {
                    Spacer()
                    Button("跳过") {
                        withAnimation {
                            isPresented = false
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
                }
                
                Spacer()
                
                // 页面内容
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 500)
                
                // 页面指示器
                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? pages[currentPage].color : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(currentPage == index ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // 按钮
                if currentPage < pages.count - 1 {
                    Button {
                        withAnimation {
                            currentPage += 1
                        }
                    } label: {
                        Text("下一步")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(pages[currentPage].color)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 32)
                } else {
                    Button {
                        withAnimation {
                            isPresented = false
                        }
                    } label: {
                        Text("开始使用")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(pages[currentPage].color)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
            }
        }
    }
}

/// 引导页面数据
struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

/// 单个引导页视图
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 32) {
            Image(systemName: page.icon)
                .font(.system(size: 80))
                .foregroundColor(page.color)
                .padding()
                .background(
                    Circle()
                        .fill(page.color.opacity(0.1))
                        .frame(width: 160, height: 160)
                )
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}

/// 提示卡片
struct TipCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}

#Preview("提示卡片") {
    TipCard(
        icon: "lightbulb.fill",
        title: "每天记录",
        description: "坚持每天记录心情，发现情绪规律",
        color: .orange
    )
    .padding()
}

