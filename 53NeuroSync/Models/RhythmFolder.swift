//
//  RhythmFolder.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

struct RhythmFolder: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var rhythmIds: [UUID]

    init(id: UUID = UUID(), name: String, rhythmIds: [UUID] = []) {
        self.id = id
        self.name = name
        self.rhythmIds = rhythmIds
    }
}
