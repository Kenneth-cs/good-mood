//
//  NoteInputView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 笔记输入视图
struct NoteInputView: View {
    @Binding var text: String
    let maxLength: Int = 50
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 输入框
            ZStack(alignment: .topLeading) {
                // 背景
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(height: 100)
                
                // 占位文字
                if text.isEmpty {
                    Text("记录一下今天的心情...")
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                }
                
                // 文本编辑器
                TextEditor(text: $text)
                    .focused($isFocused)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(height: 100)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .onChange(of: text) { oldValue, newValue in
                        // 限制字数
                        if newValue.count > maxLength {
                            text = String(newValue.prefix(maxLength))
                        }
                    }
            }
            
            // 字数统计
            HStack {
                Spacer()
                Text("\(text.count)/\(maxLength)")
                    .font(.caption)
                    .foregroundColor(text.count >= maxLength ? .red : .secondary)
            }
        }
    }
}

#Preview {
    NoteInputView(text: .constant(""))
        .padding()
}

