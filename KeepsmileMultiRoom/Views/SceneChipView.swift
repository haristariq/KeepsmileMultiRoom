import SwiftUI

struct SceneChipView: View {
    let scene: LightScene
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 6) {
            Text(scene.emoji)
            Text(scene.name)
                .font(.subheadline)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 999)
                .fill(isSelected ? scene.color.opacity(0.25) : Color.gray.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 999)
                .stroke(isSelected ? scene.color : Color.secondary.opacity(0.4), lineWidth: 1)
        )
    }
}
