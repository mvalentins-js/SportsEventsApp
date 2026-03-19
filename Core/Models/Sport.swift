//
//  Event.swift
//
//
//  Created by Monika Stoyanova on 17.03.26.
//

import Foundation

struct Sport: Decodable {
    let id: String
    let name: String
    let events: [Event]

    enum CodingKeys: String, CodingKey {
        case id = "i"
        case name = "d"
        case events = "e"
    }
}
