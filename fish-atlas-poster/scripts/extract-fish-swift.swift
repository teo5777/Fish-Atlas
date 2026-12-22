import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
    fatalError("Unable to read source image")
}
let width = image.width
let height = image.height
let pixelSize = 4
let rowSize = width * pixelSize
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)
guard let colorSpace else { fatalError("Unable to create color space") }
let bitmapInfo = CGBitmapInfo.byteOrder32Big.union(CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue))
var pixels = [UInt8](repeating: 0, count: height * rowSize)
guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: rowSize, space: colorSpace, bitmapInfo: bitmapInfo.rawValue) else { fatalError("Unable to create bitmap context") }
context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

func isPaper(_ offset: Int) -> Bool {
    let red = Int(pixels[offset])
    let green = Int(pixels[offset + 1])
    let blue = Int(pixels[offset + 2])
    return min(red, green, blue) > 228 && max(red, green, blue) - min(red, green, blue) < 20
}

var exterior = [Bool](repeating: false, count: width * height)
var queue = [Int]()
func addPaper(_ index: Int) {
    if exterior[index] || !isPaper(index * pixelSize) { return }
    exterior[index] = true
    queue.append(index)
}
for x in 0..<width {
    addPaper(x)
    addPaper((height - 1) * width + x)
}
for y in 0..<height {
    addPaper(y * width)
    addPaper(y * width + width - 1)
}
var cursor = 0
while cursor < queue.count {
    let index = queue[cursor]
    cursor += 1
    let x = index % width
    let y = index / width
    if x > 0 { addPaper(index - 1) }
    if x + 1 < width { addPaper(index + 1) }
    if y > 0 { addPaper(index - width) }
    if y + 1 < height { addPaper(index + width) }
}

var minX = width
var minY = height
var maxX = 0
var maxY = 0
for y in 0..<height {
    for x in 0..<width {
        let index = y * width + x
        let offset = index * pixelSize
        if exterior[index] {
            pixels[offset + 3] = 0
        } else {
            minX = min(minX, x)
            minY = min(minY, y)
            maxX = max(maxX, x)
            maxY = max(maxY, y)
        }
    }
}
let padding = 24
let cropX = max(0, minX - padding)
let cropY = max(0, minY - padding)
let cropWidth = min(width - cropX, maxX - minX + padding * 2 + 1)
let cropHeight = min(height - cropY, maxY - minY + padding * 2 + 1)
let cropRowSize = cropWidth * pixelSize
var cropped = [UInt8](repeating: 0, count: cropHeight * cropRowSize)
for y in 0..<cropHeight {
    let start = (cropY + y) * rowSize + cropX * pixelSize
    let target = y * cropRowSize
    cropped.replaceSubrange(target..<(target + cropRowSize), with: pixels[start..<(start + cropRowSize)])
}
guard let provider = CGDataProvider(data: Data(cropped) as CFData) else { fatalError("Unable to create image data") }
guard let output = CGImage(width: cropWidth, height: cropHeight, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: cropRowSize, space: colorSpace, bitmapInfo: bitmapInfo, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { fatalError("Unable to create output image") }
guard let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[2]) as CFURL, UTType.png.identifier as CFString, 1, nil) else { fatalError("Unable to create PNG destination") }
CGImageDestinationAddImage(destination, output, nil)
if !CGImageDestinationFinalize(destination) { fatalError("Unable to save output image") }
print("Extracted fish bounds: \(cropWidth)×\(cropHeight)")
