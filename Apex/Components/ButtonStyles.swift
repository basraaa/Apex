import SwiftUI

// MARK: - Primary Button Style

struct PrimaryButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .apexLabelMedium
            case .medium: return .apexTitleSmall
            case .large: return .apexTitleMedium
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 12
            case .medium: return 16
            case .large: return 20
            }
        }
    }
    
    let size: Size
    let isFullWidth: Bool
    
    init(size: Size = .medium, isFullWidth: Bool = true) {
        self.size = size
        self.isFullWidth = isFullWidth
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .fill(Color.apexGradient)
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Secondary Button Style

struct SecondaryButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .apexLabelMedium
            case .medium: return .apexTitleSmall
            case .large: return .apexTitleMedium
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 12
            case .medium: return 16
            case .large: return 20
            }
        }
    }
    
    let size: Size
    let isFullWidth: Bool
    
    init(size: Size = .medium, isFullWidth: Bool = true) {
        self.size = size
        self.isFullWidth = isFullWidth
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .fontWeight(.medium)
            .foregroundColor(.apexAccent)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .stroke(Color.apexAccent, lineWidth: 1.5)
                    .background(
                        RoundedRectangle(cornerRadius: size.height / 2)
                            .fill(configuration.isPressed ? Color.apexAccent.opacity(0.1) : Color.clear)
                    )
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Tertiary Button Style

struct TertiaryButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .apexLabelMedium
            case .medium: return .apexTitleSmall
            case .large: return .apexTitleMedium
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 12
            case .medium: return 16
            case .large: return 20
            }
        }
    }
    
    let size: Size
    let isFullWidth: Bool
    
    init(size: Size = .medium, isFullWidth: Bool = false) {
        self.size = size
        self.isFullWidth = isFullWidth
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .fontWeight(.medium)
            .foregroundColor(.apexTextSecondary)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .fill(configuration.isPressed ? Color.apexSurface : Color.clear)
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Destructive Button Style

struct DestructiveButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .apexLabelMedium
            case .medium: return .apexTitleSmall
            case .large: return .apexTitleMedium
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 12
            case .medium: return 16
            case .large: return 20
            }
        }
    }
    
    let size: Size
    let isFullWidth: Bool
    
    init(size: Size = .medium, isFullWidth: Bool = true) {
        self.size = size
        self.isFullWidth = isFullWidth
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .fill(Color.apexError)
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Icon Button Style

struct IconButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var dimension: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var iconSize: Font {
            switch self {
            case .small: return .title3
            case .medium: return .title2
            case .large: return .title
            }
        }
    }
    
    let size: Size
    let backgroundColor: Color
    let foregroundColor: Color
    
    init(size: Size = .medium, backgroundColor: Color = .apexSurface, foregroundColor: Color = .apexAccent) {
        self.size = size
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.iconSize)
            .foregroundColor(foregroundColor)
            .frame(width: size.dimension, height: size.dimension)
            .background(
                Circle()
                    .fill(backgroundColor)
                    .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            )
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Floating Action Button Style

struct FloatingActionButtonStyle: ButtonStyle {
    let backgroundColor: Color
    let foregroundColor: Color
    
    init(backgroundColor: Color = .apexAccent, foregroundColor: Color = .white) {
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2)
            .fontWeight(.semibold)
            .foregroundColor(foregroundColor)
            .frame(width: 56, height: 56)
            .background(
                Circle()
                    .fill(backgroundColor)
                    .shadow(color: backgroundColor.opacity(0.3), radius: 8, x: 0, y: 4)
                    .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Chip Button Style

struct ChipButtonStyle: ButtonStyle {
    let isSelected: Bool
    let color: Color
    
    init(isSelected: Bool = false, color: Color = .apexAccent) {
        self.isSelected = isSelected
        self.color = color
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.apexLabelMedium)
            .fontWeight(.medium)
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? color : Color.clear)
                    .overlay(
                        Capsule()
                            .stroke(color, lineWidth: 1.5)
                    )
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Card Button Style

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.apexSurface)
                    .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
                    .opacity(configuration.isPressed ? 0.8 : 1.0)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Premium Button Style

struct PremiumButtonStyle: ButtonStyle {
    enum Size {
        case small
        case medium
        case large
        
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 44
            case .large: return 56
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .apexLabelMedium
            case .medium: return .apexTitleSmall
            case .large: return .apexTitleMedium
            }
        }
    }
    
    let size: Size
    let isFullWidth: Bool
    
    init(size: Size = .medium, isFullWidth: Bool = true) {
        self.size = size
        self.isFullWidth = isFullWidth
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(size.font)
            .fontWeight(.bold)
            .foregroundColor(.black)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(height: size.height)
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: size.height / 2)
                    .fill(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            )
            .overlay(
                HStack(spacing: 4) {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                        .foregroundColor(.black)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            )
            .shadow(color: .yellow.opacity(0.3), radius: 8, x: 0, y: 4)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview("Button Styles") {
    ScrollView {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("Primary Buttons")
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Button("Large Primary") {}
                    .buttonStyle(PrimaryButtonStyle(size: .large))
                
                Button("Medium Primary") {}
                    .buttonStyle(PrimaryButtonStyle(size: .medium))
                
                Button("Small Primary") {}
                    .buttonStyle(PrimaryButtonStyle(size: .small, isFullWidth: false))
            }
            
            VStack(spacing: 12) {
                Text("Secondary Buttons")
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Button("Secondary Button") {}
                    .buttonStyle(SecondaryButtonStyle())
                
                Button("Tertiary Button") {}
                    .buttonStyle(TertiaryButtonStyle())
            }
            
            VStack(spacing: 12) {
                Text("Icon Buttons")
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                HStack(spacing: 16) {
                    Button {
                    } label: {
                        Image(systemName: "heart.fill")
                    }
                    .buttonStyle(IconButtonStyle(size: .small))
                    
                    Button {
                    } label: {
                        Image(systemName: "message.fill")
                    }
                    .buttonStyle(IconButtonStyle(size: .medium))
                    
                    Button {
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(FloatingActionButtonStyle())
                }
            }
            
            VStack(spacing: 12) {
                Text("Special Buttons")
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                Button("Upgrade to Premium") {}
                    .buttonStyle(PremiumButtonStyle())
                
                Button("Delete Session") {}
                    .buttonStyle(DestructiveButtonStyle())
            }
            
            VStack(spacing: 12) {
                Text("Chip Buttons")
                    .font(.apexTitleMedium)
                    .foregroundColor(.apexTextPrimary)
                
                HStack(spacing: 12) {
                    Button("Selected") {}
                        .buttonStyle(ChipButtonStyle(isSelected: true))
                    
                    Button("Unselected") {}
                        .buttonStyle(ChipButtonStyle(isSelected: false))
                }
            }
        }
        .padding()
    }
    .background(Color.apexBackground)
}
