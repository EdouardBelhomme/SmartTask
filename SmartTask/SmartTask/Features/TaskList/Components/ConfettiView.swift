//
//  ConfettiView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import SwiftUI

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var x: Double
    var y: Double
    var color: Color
    var width: Double
    var height: Double
    var rotation: Double
    var opacity: Double
}

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    let colors: [Color] = [.red, .blue, .green, .yellow, .pink, .purple, .orange, .cyan]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Rectangle()
                        .fill(particle.color)
                        .frame(width: particle.width, height: particle.height)
                        .rotationEffect(.degrees(particle.rotation))
                        .opacity(particle.opacity)
                        .position(x: particle.x, y: particle.y)
                }
            }
            .onAppear {
                spawnParticles(in: geometry.size)
            }
        }
    }
    
    private func spawnParticles(in size: CGSize) {
        // 1. Initial State (At the top, scattered)
        for _ in 0..<60 {
            let p = ConfettiParticle(
                x: Double.random(in: 0...size.width),
                y: -20, // Start just above the screen
                color: colors.randomElement() ?? .blue,
                width: Double.random(in: 6...12),
                height: Double.random(in: 4...10),
                rotation: Double.random(in: 0...360),
                opacity: 1.0
            )
            particles.append(p)
        }
        
        // 2. Falling Animation
        for i in 0..<particles.count {
            withAnimation(.easeIn(duration: Double.random(in: 1.5...3.0))) {
                particles[i].y = size.height + 50 // Fall to the bottom
                particles[i].x += Double.random(in: -50...50) // Slight sway
                particles[i].rotation += Double.random(in: 360...720) // Spin while falling
            }
            
            withAnimation(.easeIn(duration: 3.0).delay(1.0)) {
                particles[i].opacity = 0 // Fade out near the bottom
            }
        }
        
        // Cleanup
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            particles.removeAll()
        }
    }
}
