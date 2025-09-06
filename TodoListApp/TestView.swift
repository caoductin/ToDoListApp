//
//  TestView.swift
//  TodoListApp
//
//  Created by TEAMS on 8/28/25.
//

import SwiftUI

struct ImageModel: Identifiable {
    var id: String = UUID().uuidString
    var altText: String
    var image: String
}

let images: [ImageModel] = [
    // https://www.pexels.com/photo/green-palm-tree-near-white-and-black-dome-building-under-blue-sky-9002742/
    .init(altText: "Mo Eid", image: "Pic 1"),

    // https://www.pexels.com/photo/a-gradient-wallpaper-7135121/
    .init(altText: "Codioful", image: "Pic 2"),

    // https://www.pexels.com/photo/high-speed-photography-of-colorful-ink-diffusion-in-water-9669094/
    .init(altText: "Cottonbro", image: "Pic 3"),

    // https://www.pexels.com/photo/multicolored-abstract-painting-2868948/
    .init(altText: "Anni", image: "Pic 4"),
]

struct LoopingStackView: View {
    
    var body: some View {
        NavigationStack {
            VStack {
                LoopingStack {
                    ForEach(images, id: \.id) { image in
                        Image(image.image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 35))
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 35)
                                    .fill(.background)
                            )
                    }
                }
                .navigationTitle("Looping Stack")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.gray.opacity(0.2))
            }
        }
    }
}

struct LoopingStack<Content: View>: View {
    var visibleCardsCount: Int = 2
    @ViewBuilder var content: Content
    @State private var rotation: Int = 0
    var body: some View {
        Group(subviews: content) { collection in
            let collection = collection.rotateFromLeft(by: rotation)
            let count = collection.count
            
            ZStack {
                ForEach(collection) { view in
                    let index = collection.index(view)
                    let zIndex = Double(count - index)

                    LoopingStackCardView(
                        index: index, count: count,
                        visibleCardsCount: visibleCardsCount,rotation: $rotation
                    ) {
                        view
                    }
                    .zIndex(zIndex)
                }
            }
        }
    }
}

private struct LoopingStackCardView<Content: View>: View {
    var index: Int
    var count: Int
    var visibleCardsCount: Int
    @Binding var rotation: Int

    @ViewBuilder var content: Content
    @State private var offset: CGFloat = .zero

    @State private var viewSize: CGSize = .zero
    var body: some View {
        let extraOffset = min(
            CGFloat(index) * 20, CGFloat(visibleCardsCount) * 20)
        let scale = 1 - min(CGFloat(index) * 0.07, CGFloat(visibleCardsCount) * 0.07)
        let rotation = max(min(-offset / viewSize.width, 1), 0) * -40
        
        content
            .onGeometryChange(
                for: CGSize.self,
                of: {
                    $0.size
                },
                action: {
                    viewSize = $0
                }
            )
            .offset(x: extraOffset)
            .animation(.smooth(duration: 0.25, extraBounce: 0),value: index)
            .scaleEffect(scale, anchor: .trailing)
            .offset(x: offset)
            .rotation3DEffect(
                .init(degrees: rotation), axis: (0, 1, 0), anchor: .center,
                perspective: 0.5
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let xOffset = -max(
                            -value.translation.width, 0)
                        offset = xOffset
                    }
                    .onEnded { value in
                        let xVelocity = max(
                            -value.velocity.width / 5 , 0)
                        if (-offset + xVelocity) > (viewSize.width * 0.65) {
                            pushToNextCard()
                        } else {
                            withAnimation(
                                .smooth(
                                    duration: 0.3, extraBounce: 0)
                            ) {
                                offset = .zero
                            }

                        }

                    },
                isEnabled: index == 0 && count > 1
            )
    }

    private func pushToNextCard() {
        withAnimation(
            .smooth(
                duration: 0.3, extraBounce: 0),
            completionCriteria: .logicallyComplete
        ) {
            offset = -viewSize.width
        } completion: {
            rotation += 1
            withAnimation(.smooth(duration: 0.25, extraBounce: 0)) {
                offset = .zero
            }
        }

    }
}

extension SubviewsCollection {
    
    func rotateFromLeft(by: Int) -> [SubviewsCollection.Element] {
        let moveIndex = by % count
        let rotatedElements = Array(self[moveIndex...]) + Array(self[0..<moveIndex])
        
        return rotatedElements
    }
    
    func index(_ item: SubviewsCollection.Element) -> Int {
        firstIndex(where: { $0.id == item.id }) ?? 0
    }
}

extension [SubviewsCollection.Element] {
    func index(_ item: SubviewsCollection.Element) -> Int {
        firstIndex(where: { $0.id == item.id }) ?? 0
    }
}

#Preview {
    LoopingStackView()
}
