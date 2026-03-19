//
//  Event.swift
//
//
//  Created by Monika Stoyanova on 17.03.26.
//

import Foundation

struct Event: Decodable {
    let id: String
    let sportId: String
    let name: String
    let timestamp: TimeInterval

    enum CodingKeys: String, CodingKey {
        case id = "i"
        case sportId = "si"
        case name = "d"
        case timestamp = "tt"
    }
}

extension Event {
    var startDate: Date {
        Date(timeIntervalSince1970: timestamp)
    }
}
