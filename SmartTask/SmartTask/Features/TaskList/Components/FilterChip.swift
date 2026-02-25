//
//  FilterChip.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let icon: String
    var color: Color = Color.Brand.primary
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .foregroundStyle(isSelected ? .white : Color.primary)
            .background(
                isSelected
                    ? color.opacity(0.85) : Color.cardBackground,
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
    }
}
