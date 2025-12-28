import SwiftUI

@MainActor
class ObedienceManager: ObservableObject {
    static let shared = ObedienceManager()
    
    @Published var obedienceScore: Int = 100
    @Published var consecutiveSnoozes: Int = 0
    
    // Config
    let maxSnoozesAllowed = 2
    let minScore = 0
    let maxScore = 100
    let sadFaceThreshold = 30
    
    func registerSnooze() {
        consecutiveSnoozes += 1
        print("Snoozed! Consecutive count: \(consecutiveSnoozes)")
        
        if consecutiveSnoozes > maxSnoozesAllowed {
            decrementObedience()
        }
    }
    
    func registerCompletion() {
        consecutiveSnoozes = 0
        print("Completed! Snooze count reset.")
        
        // Optional: Increment score on completion? 
        // For now, requirement only specifies decrement.
        // Let's cap it at 100 just in case we add increment logic.
    }
    
    private func decrementObedience() {
        // Decrease by 10 or some value? Requirement says "decreases a counter".
        // Let's assume -10 per excessive snooze for now to make it noticeable.
        obedienceScore = max(minScore, obedienceScore - 10)
        print("Obedience decreased! Current score: \(obedienceScore)")
    }
    
    var isSad: Bool {
        return obedienceScore < sadFaceThreshold
    }
}
