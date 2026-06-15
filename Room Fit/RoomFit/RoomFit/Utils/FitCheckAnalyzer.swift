import SwiftUI

struct FitCheckAnalyzer {
    static func analyze(layout: RFLayout) -> FitCheckResult {
        var warnings: [PassageWarning] = []
        var score = 100
        var blockedDoor = false
        var overlapCount = 0
        var outOfBoundsCount = 0

        let minPassage: Double = 60 // cm — minimum walkable corridor

        for furniture in layout.furniture {
            // Check out of bounds
            let rect = furnitureRect(furniture)
            if rect.minX < 0 || rect.minY < 0 ||
               rect.maxX > layout.roomWidth || rect.maxY > layout.roomHeight {
                outOfBoundsCount += 1
                score -= 15
                warnings.append(PassageWarning(
                    description: "\(furniture.name) is outside room bounds",
                    severity: .error))
            }

            // Check door blocking
            let doorRect = doorAccessRect(layout: layout)
            if rect.intersects(doorRect) {
                blockedDoor = true
                score -= 30
                warnings.append(PassageWarning(
                    description: "\(furniture.name) blocks the door",
                    severity: .error))
            }

            // Check passage width around furniture
            let leftPassage = rect.minX
            let rightPassage = layout.roomWidth - rect.maxX
            let topPassage = rect.minY
            let bottomPassage = layout.roomHeight - rect.maxY

            if [leftPassage, rightPassage, topPassage, bottomPassage].filter({ $0 > 0 && $0 < minPassage }).count > 2 {
                score -= 10
                warnings.append(PassageWarning(
                    description: "Narrow passage around \(furniture.name) (<\(Int(minPassage))cm)",
                    severity: .warning))
            }
        }

        // Check overlaps between furniture pieces
        for i in 0..<layout.furniture.count {
            for j in (i+1)..<layout.furniture.count {
                let r1 = furnitureRect(layout.furniture[i])
                let r2 = furnitureRect(layout.furniture[j])
                if r1.intersects(r2) {
                    overlapCount += 1
                    score -= 20
                    warnings.append(PassageWarning(
                        description: "\(layout.furniture[i].name) overlaps with \(layout.furniture[j].name)",
                        severity: .error))
                }
            }
        }

        return FitCheckResult(
            blockedDoor: blockedDoor,
            narrowPassages: warnings,
            overlapCount: overlapCount,
            outOfBoundsCount: outOfBoundsCount,
            score: max(0, score))
    }

    static func furnitureRect(_ f: RFFurniture) -> CGRect {
        // Use rotated bounding box
        let rad = f.rotation * .pi / 180
        let cosA = abs(cos(rad))
        let sinA = abs(sin(rad))
        let bw = f.width * cosA + f.depth * sinA
        let bh = f.width * sinA + f.depth * cosA
        return CGRect(x: f.x - bw/2, y: f.y - bh/2, width: bw, height: bh)
    }

    static func doorAccessRect(layout: RFLayout) -> CGRect {
        let clearance: Double = 80 // 80cm door swing clearance
        switch layout.doorWall {
        case .bottom:
            return CGRect(x: layout.doorX - layout.doorWidth/2,
                         y: layout.roomHeight - clearance,
                         width: layout.doorWidth, height: clearance)
        case .top:
            return CGRect(x: layout.doorX - layout.doorWidth/2,
                         y: 0, width: layout.doorWidth, height: clearance)
        case .left:
            return CGRect(x: 0, y: layout.doorY - layout.doorWidth/2,
                         width: clearance, height: layout.doorWidth)
        case .right:
            return CGRect(x: layout.roomWidth - clearance,
                         y: layout.doorY - layout.doorWidth/2,
                         width: clearance, height: layout.doorWidth)
        }
    }
}
