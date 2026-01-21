import SwiftUI

struct SceneChipView: View {
    let scene: LightScene
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            // Emoji circle
            ZStack {
                Circle()
                    .fill(
                        isSelected
                            ? scene.color.opacity(0.3)
                            : Color.white.opacity(0.08)
                    )
                    .frame(width: 56, height: 56)
                
                if isSelected {
                    Circle()
                        .stroke(scene.color, lineWidth: 2)
                        .frame(width: 56, height: 56)
                }
                
                Text(scene.emoji)
                    .font(.system(size: 26))
            }
            
            // Name
            Text(scene.name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? .white : .gray)
        }
        .frame(width: 70)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.white.opacity(0.08) : Color.clear)
        )
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
