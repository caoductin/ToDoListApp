//
//  InfinitiesCalenderView.swift
//  TodoListApp
//
//  Created by TEAMS on 9/5/25.
//

import SwiftUI

struct InfinitiesCalenderView: View {
    @State private var currentPage: Date = .now
    @State var selectedDate: Date = .now
    @State var currentMonth: Date = .now
    var body: some View {
        VStack(spacing: 0) {
            PagedInfiniteScrollView(
                content: { index in
                    CalendarView(
                        currentMonth: index,
                        selectedDate: $selectedDate,
                        onDateSelected: { _ in
                        }
                    ).background(.green)
                        .frame(maxHeight: .infinity, alignment: .top)
                }, currentPage: $currentPage)
            
            HStack {
                Button(action: {
                    currentPage = shiftMonths(currentPage, -1)
                }) {
                    Text("Previous")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                
                Button(action: {
                    currentPage = shiftMonths(currentPage, 1)
                }) {
                    Text("Next")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
            }
            .padding(.bottom, 16)
        }
    }
    
    private func shiftMonths(_ currentDate: Date, _ offset: Int) -> Date {
        return Calendar.current.date(
            byAdding: .month, value: offset, to: currentDate) ?? currentDate
    }
    
    private func shiftDate(currentDate: Date, offset: Int) -> Date {
        return Calendar.current.date(
            byAdding: .day, value: offset, to: currentDate) ?? currentDate
    }
}

#Preview {
    InfinitiesCalenderView()
}
