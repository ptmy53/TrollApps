//
//  Buttons.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-15.
//

import SwiftUI

public struct AppStoreStyle: ButtonStyle {
    let type: String
    let dissabled: Bool

    public init(type: String, dissabled: Bool, extraWidth: CGFloat = 0) {
        self.type = type
        self.dissabled = dissabled
    }

    public func makeBody(configuration: Self.Configuration) -> some View {
        let (foregroundColor, fill) = colors(forType: type)

        configuration.label
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(dissabled ? Color.secondary : foregroundColor)
            .padding(.horizontal, 14)
            .frame(height: 30, alignment: .center)
            .frame(minWidth: 78)
            .background(
                Capsule()
                    .fill(fill)
                    .opacity(dissabled ? 0.35 : (type == "blue" || type == "pink" ? 1 : 0.16))
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

public struct LongButtonStyle: ButtonStyle {
    let type: String
    let dissabled: Bool

    public init(type: String, dissabled: Bool, extraWidth: CGFloat = 0) {
        self.type = type
        self.dissabled = dissabled
    }

    public func makeBody(configuration: Self.Configuration) -> some View {
        let (foregroundColor, fill) = colors(forType: type)

        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(dissabled ? Color.secondary : foregroundColor)
            .padding(.horizontal, 18)
            .frame(height: 50, alignment: .center)
            .frame(maxWidth: 350)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(fill)
                    .opacity(dissabled ? 0.35 : (type == "blue" || type == "pink" ? 1 : 0.16))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

private func colors(forType type: String) -> (Color, Color) {
    switch type {
    case "blue":
        return (.white, Color("AccentColor"))
    case "pink":
        return (.white, Color.pink)
    case "gray":
        return (Color("AccentColor"), Color("AccentColor"))
    default:
        return (Color("AccentColor"), Color("AccentColor"))
    }
}
