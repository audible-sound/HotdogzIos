//
//  HotdogModelHelper.swift
//  HotdogzIos
//
//  Created by Siegle Audy wallace on 26/07/25.
//

import UIKit
import CoreML

class HotdogModelHelper {
    static let instance = HotdogModelHelper()
    private let model: HotdogModel
    private let inputSize = CGSize(width: 224, height: 224)
    
    enum HotdogModelError: Error {
        case imageConversionFailed
        case predictionFailed(Error)
        
        var localizedDescription: String {
            switch self {
            case .imageConversionFailed:
                return "Failed to convert image to pixel buffer"
            case .predictionFailed(let error):
                return "Model prediction failed: \(error.localizedDescription)"
            }
        }
    }
    
    private init() {
        do {
            self.model = try HotdogModel(configuration: MLModelConfiguration())
        } catch {
            fatalError("Failed to load Core ML model: \(error)")
        }
    }
    
    private func imageToBuffer(image: UIImage) -> CVPixelBuffer?{
        let attributes = [
            kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
            kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue
        ] as CFDictionary
        
        var pixelBuffer: CVPixelBuffer?
        
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault, Int(inputSize.width),
            Int(inputSize.height),
            kCVPixelFormatType_32ARGB,
            attributes,
            &pixelBuffer)
        
        guard (status == kCVReturnSuccess) else {
            return nil
        }
        
        CVPixelBufferLockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))
        
        let pixelData = CVPixelBufferGetBaseAddress(pixelBuffer!)
        let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
        
        let context = CGContext(
            data: pixelData,
            width: Int(inputSize.width),
            height: Int(inputSize.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer!),
            space: rgbColorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        
        context?.translateBy(x: 0, y: inputSize.height)
        context?.scaleBy(x: 1.0, y: -1.0)
        
        UIGraphicsPushContext(context!)
        image.draw(in: CGRect(x: 0, y: 0, width: inputSize.width, height: inputSize.height))
        UIGraphicsPopContext()
        
        CVPixelBufferUnlockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))
        
        return pixelBuffer
    }
    
    func predictHotdog(image: UIImage) throws -> String {
        if let pixelBuffer = imageToBuffer(image: image) {
            do {
                let prediction = try model.prediction(image: pixelBuffer)
                if (prediction.classLabel == "not_hotdog") {
                    return "Not Hotdog"
                } else {
                    return "Hotdog"
                }
                
            } catch {
                throw HotdogModelError.predictionFailed(error)
            }
        } else {
            throw HotdogModelError.imageConversionFailed
        }
    }
}
