//
//  ImagePreviewMode.swift
//  CBNote
//
//  Created by Cizzuk on 2026/06/24.
//

import Foundation

enum ImagePreviewMode: String, CaseIterable, Identifiable {
    case off, fixed, small, large

    static var `default`: ImagePreviewMode = .large
    var id: String { self.rawValue }

    var displayName: LocalizedStringResource {
        switch self {
        case .off:
            return "Off"
        case .fixed:
            return "Fixed"
        case .small:
            return "Small"
        case .large:
            return "Large"
        }
    }
}
