import SwiftUI
import UIKit

enum MonsoonColor {
    static let paper = adaptive(0xF1F5F2, 0x121F26)
    static let card = adaptive(0xFFFEF9, 0x1C2B33)
    static let ink = adaptive(0x122B37, 0xF1FBFA)
    static let secondary = adaptive(0x455D64, 0xB4CBCF)
    static let border = adaptive(0xD3DEDA, 0x38505A)
    static let tint = adaptive(0x125C55, 0xA9E8D7)
    static let onTint = adaptive(0xFFFFFF, 0x112D2B)
    static let open = adaptive(0x0B6358, 0xA4E5CF)
    static let openWash = adaptive(0xDDEFE6, 0x233C3B)
    static let closed = adaptive(0x8C3328, 0xFFBCAB)
    static let closedWash = adaptive(0xF9E4D8, 0x472E2E)
    static let mapLand = adaptive(0xE4ECE0, 0x253A38)
    static let field = adaptive(0xCBDCC8, 0x344B42)
    static let water = adaptive(0x8AC7D7, 0x386579)
    static let bank = adaptive(0x638E97, 0x558696)
    static let road = adaptive(0x738588, 0xA1B7B9)
    static let hero = Color(red: 0.07, green: 0.15, blue: 0.22)

    private static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((value >> 16) & 255) / 255,
                green: CGFloat((value >> 8) & 255) / 255,
                blue: CGFloat(value & 255) / 255, alpha: 1
            )
        })
    }
}

struct MonsoonAction: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(MonsoonColor.onTint)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(MonsoonColor.tint, in: RoundedRectangle(cornerRadius: 15))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
