//
//  File.swift
//  WorkshopFeature
//
//  Created by Fernanda Carvalho on 09/09/26.
//

import Foundation
import GenerationKit
import UIKit

@MainActor
protocol WorkshopViewModeling {
    func verifyCurrentState()
    func didCapture(_ image: UIImage) async
    func retakePhoto()
    func toggleTrait(_ trait: Trait)
    func nameIt() async
}
