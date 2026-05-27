//
//  ContentView.swift
//  SwiftUITest
//
//  Created by DCloud-iOS-XHY on 2025/7/24.
//

import SwiftUI
import QuartzCore

struct ContentView: View {
    var body: some View {
        View4050Text()
    }
}

struct View4050Text: View {
    @State private var gridData: [[Int]] = []
    @State private var resultText = "total: --ms"
    @State private var startTime: CFAbsoluteTime = 0
    @State private var measureToken = 0

    let numberOfRows = 50
    let numberOfColumns = 40
    let cellBackgroundColor = Color(red: 133 / 255.0, green: 216 / 255.0, blue: 180 / 255.0)
    let spacing: CGFloat = 1
    let labelFontSize: CGFloat = 5

    var body: some View {
        VStack(spacing: 0) {
            Button(action: addTapped) {
                Text("同屏显示4050个元素-SwiftUI")
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(red: 22 / 255.0, green: 119 / 255.0, blue: 255 / 255.0))
                    .cornerRadius(8)
            }
            .padding(16)

            Text(resultText)
                .font(.system(size: 14))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 20)

            VStack(alignment: .leading, spacing: spacing) {
                ForEach(0..<gridData.count, id: \.self) { row in
                    HStack(alignment: .top, spacing: spacing) {
                        ForEach(0..<gridData[row].count, id: \.self) { col in
                            Text("\(gridData[row][col])")
                                .font(.system(size: labelFontSize))
                                .lineLimit(1)
                                .fixedSize()
                                .background(cellBackgroundColor)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(RenderCommitObserver(token: measureToken) {
                finishMeasure()
            })
        }
        .background(Color.white)
    }

    func addTapped() {
        // 对齐 JS 4050 页面的统计口径：从点击回调开始计时，对应 ShowEvent() 中的 startime = Date.now()。
        startTime = CFAbsoluteTimeGetCurrent()
        resultText = "total: --ms"

        var newGrid: [[Int]] = []
        for _ in 0..<numberOfRows {
            var row: [Int] = []
            for col in 0..<numberOfColumns {
                row.append(col)
            }
            newGrid.append(row)
        }
        gridData = newGrid
        measureToken += 1
    }

    func finishMeasure() {
        let end = CFAbsoluteTimeGetCurrent()
        let timeElapsed = (end - startTime) * 1000
        resultText = String(format: "total: %.2fms", timeElapsed)
    }
}

private struct RenderCommitObserver: UIViewRepresentable {
    let token: Int
    let onCommit: () -> Void

    func makeUIView(context: Context) -> UIView {
        UIView(frame: .zero)
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard token > 0, context.coordinator.lastToken != token else { return }
        context.coordinator.lastToken = token

        // SwiftUI 更新已经下发到 UIKit，再用 CATransaction completion 作为 UI 变更提交完成的统计结束点。
        CATransaction.begin()
        CATransaction.setCompletionBlock {
            onCommit()
        }
        CATransaction.commit()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var lastToken = 0
    }
}

#Preview {
    ContentView()
}
