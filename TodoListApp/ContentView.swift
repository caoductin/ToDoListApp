//
//  ContentView.swift
//  TodoListApp
//
//  Created by TEAMS on 8/28/25.
//

import SwiftUI

struct ContentView: View {
    let colors: [Color] = [.red, .green, .blue]
    @State var selectedDate: Date = Date.now
    @State var currentMonth: Date = Date.now

    var body: some View {
        VStack(alignment: .leading) {
            GeometryReader { geometry in
                InfiniteTabPageView(width: geometry.size.width) { page in
                    CalendarView(
                        currentMonth: shiftMonth(
                            from: currentMonth, offset: page),
                        selectedDate: $selectedDate,
                        onDateSelected: { date in

                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(colors[(page % 3 + 3) % 3])
                    .onAppear {
                        print("this view for page \(page) is appeared")
                    }
                    .frame(height: 300)
                }
            }

        }
    }

    private func shiftMonth(from date: Date, offset: Int) -> Date {
        return Calendar.current.date(byAdding: .month, value: offset, to: date)
            ?? date
    }
}

struct InfiniteTabPageView<Content: View>: View {
    @GestureState private var translation: CGFloat = .zero
    @State private var currentPage: Int = 0
    @State private var offset: CGFloat = .zero

    private let width: CGFloat
    private let animationDuration: CGFloat = 0.25
    let content: (_ page: Int) -> Content

    init(
        width: CGFloat = 390,
        @ViewBuilder content: @escaping (_ page: Int) -> Content
    ) {
        self.width = width
        self.content = content
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($translation) { value, state, _ in
                state = value.translation.width
            }
            .onEnded { value in
                offset = min(width, max(-width, value.translation.width))
                let predictEndOffset = value.predictedEndTranslation.width / 2
                withAnimation(.easeOut(duration: animationDuration)) {
                    if offset < -width / 2 || predictEndOffset < -width {
                        offset = -width
                    } else if offset > width / 2 || predictEndOffset > width {
                        offset = width
                    } else {
                        offset = 0
                    }
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + animationDuration
                ) {
                    if offset < 0 {
                        currentPage += 1
                    } else if offset > 0 {
                        currentPage -= 1
                    }
                    offset = 0
                }
            }
    }

    var body: some View {
        ZStack {
            content(pageIndex(currentPage + 2) - 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: CGFloat(1 - offsetIndex(currentPage - 1)) * width)

            content(pageIndex(currentPage + 1) + 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: CGFloat(1 - offsetIndex(currentPage + 1)) * width)

            content(pageIndex(currentPage + 0) + 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: CGFloat(1 - offsetIndex(currentPage)) * width)
        }
        .contentShape(Rectangle())
        .offset(x: offset + translation)
//        .gesture(dragGesture)
        .simultaneousGesture(dragGesture)
        .clipped()

    }

    private func pageIndex(_ x: Int) -> Int {
        // 0 0 0 3 3 3 6 6 6 . . . 周期函数
        // 用来决定 3 个 content 分别应该展示第几页
        Int((CGFloat(x) / 3).rounded(.down)) * 3
    }

    private func offsetIndex(_ x: Int) -> Int {
        // 0 1 2 0 1 2 0 1 2 ... 周期函数
        // 用来决定静止状态 3 个 content 的摆放顺序
        if x >= 0 {
            return x % 3
        } else {
            return (x + 1) % 3 + 2
        }
    }
}

struct DragBox: View {
    @GestureState private var draffOffset: CGSize = .zero

    var body: some View {
        Circle()
            .fill(Color.red)
            .offset(draffOffset)
            .gesture(
                DragGesture()
                    .updating($draffOffset) { value, state, _ in
                        state = value.translation
                    }
            )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
