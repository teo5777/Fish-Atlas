import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let arguments = CommandLine.arguments
let usage = "usage: extract-fish-clean.swift input.png output.png [background=chroma-magenta|chroma-cyan|chroma-green|chroma-blue|checker|white|gray] [threshold=24] [defringe=1] [outline-px=0]"
guard arguments.count >= 3 else { fputs(usage + "\n", stderr); exit(2) }
let inputURL = URL(fileURLWithPath: arguments[1]) as CFURL
let outputURL = URL(fileURLWithPath: arguments[2]) as CFURL
let backgroundMode = arguments.count > 3 ? arguments[3].lowercased() : "checker"
let tolerance = arguments.count > 4 ? max(4, Int(arguments[4]) ?? 24) : 24
let defringe = arguments.count > 5 ? max(0, Int(arguments[5]) ?? 1) : 1
let outlinePixels = arguments.count > 6 ? max(0, min(16, Int(arguments[6]) ?? 0)) : 0

guard let source = CGImageSourceCreateWithURL(inputURL, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("Unable to read input image") }
let width = image.width
let height = image.height
let pixelSize = 4
let rowSize = width * pixelSize
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let bitmapInfo = CGBitmapInfo.byteOrder32Big.union(CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue))
var pixels = [UInt8](repeating: 0, count: height * rowSize)
guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: rowSize, space: colorSpace, bitmapInfo: bitmapInfo.rawValue) else { fatalError("Unable to create bitmap") }
context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

func rgb(_ index: Int) -> (Double, Double, Double) {
    let offset = index * pixelSize
    let a = Double(pixels[offset + 3]) / 255.0
    if a > 0.001 {
        return (Double(pixels[offset]) / a, Double(pixels[offset + 1]) / a, Double(pixels[offset + 2]) / a)
    }
    return (0, 0, 0)
}
func alpha(_ index: Int) -> Int { Int(pixels[index * pixelSize + 3]) }
func setAlpha(_ index: Int, _ value: Int) { pixels[index * pixelSize + 3] = UInt8(max(0, min(255, value))) }
func setPremultiplied(_ index: Int, _ color: (Double, Double, Double), _ coverage: Double) {
    let offset = index * pixelSize
    let bounded = max(0, min(1, coverage))
    pixels[offset] = UInt8(max(0, min(255, color.0 * bounded)))
    pixels[offset + 1] = UInt8(max(0, min(255, color.1 * bounded)))
    pixels[offset + 2] = UInt8(max(0, min(255, color.2 * bounded)))
    pixels[offset + 3] = UInt8(max(0, min(255, bounded * 255)))
}
func distance(_ a: (Double, Double, Double), _ b: (Double, Double, Double)) -> Double {
    let red = a.0 - b.0, green = a.1 - b.1, blue = a.2 - b.2
    return sqrt(red * red + green * green + blue * blue)
}

let checkerA = (253.0, 253.0, 253.0)
let checkerB = (236.0, 236.0, 236.0)
let gray = (245.0, 245.0, 245.0)
let white = (255.0, 255.0, 255.0)
let magenta = (255.0, 0.0, 255.0)
let cyan = (0.0, 255.0, 255.0)
let green = (0.0, 255.0, 0.0)
let blue = (0.0, 102.0, 255.0)
var backgroundColors: [(Double, Double, Double)]
switch backgroundMode {
case "chroma-magenta", "magenta": backgroundColors = [magenta]
case "chroma-cyan", "cyan": backgroundColors = [cyan]
case "chroma-green", "green": backgroundColors = [green]
case "chroma-blue", "blue": backgroundColors = [blue]
case "white": backgroundColors = [white]
case "gray": backgroundColors = [gray]
default: backgroundColors = [checkerA, checkerB]
}

func isBackground(_ index: Int) -> Bool {
    let color = rgb(index)
    if alpha(index) < 8 { return true }
    return backgroundColors.contains { distance(color, $0) <= Double(tolerance) }
}

var exterior = [Bool](repeating: false, count: width * height)
var queue = [Int]()
func enqueue(_ index: Int) {
    guard !exterior[index], isBackground(index) else { return }
    exterior[index] = true
    queue.append(index)
}
for x in 0..<width { enqueue(x); enqueue((height - 1) * width + x) }
for y in 0..<height { enqueue(y * width); enqueue(y * width + width - 1) }
var cursor = 0
while cursor < queue.count {
    let index = queue[cursor]; cursor += 1
    let x = index % width; let y = index / width
    if x > 0 { enqueue(index - 1) }
    if x + 1 < width { enqueue(index + 1) }
    if y > 0 { enqueue(index - width) }
    if y + 1 < height { enqueue(index + width) }
}

var kept = [Bool](repeating: false, count: width * height)
var largestComponent = [Int]()
var componentVisited = [Bool](repeating: false, count: width * height)
for start in 0..<(width * height) {
    if exterior[start] || componentVisited[start] { continue }
    componentVisited[start] = true
    var component = [start]
    var componentCursor = 0
    while componentCursor < component.count {
        let index = component[componentCursor]; componentCursor += 1
        let x = index % width; let y = index / width
        for dy in -1...1 { for dx in -1...1 where dx != 0 || dy != 0 {
            let nx = x + dx; let ny = y + dy
            if nx < 0 || nx >= width || ny < 0 || ny >= height { continue }
            let neighbor = ny * width + nx
            if exterior[neighbor] || componentVisited[neighbor] { continue }
            componentVisited[neighbor] = true
            component.append(neighbor)
        }}
    }
    if component.count > largestComponent.count { largestComponent = component }
}
for index in largestComponent { kept[index] = true }
for index in 0..<(width * height) where !kept[index] { setAlpha(index, 0) }

// Defringe: estimate the local matte from the source pixel and recover the foreground color from nearby interior pixels.
if defringe > 0 {
    var boundary = [Bool](repeating: false, count: width * height)
    for y in 1..<(height - 1) {
        for x in 1..<(width - 1) {
            let index = y * width + x
            guard kept[index] else { continue }
            for dy in -1...1 { for dx in -1...1 where dx != 0 || dy != 0 {
                if exterior[(y + dy) * width + x + dx] { boundary[index] = true }
            }}
        }
    }
    for y in 1..<(height - 1) {
        for x in 1..<(width - 1) {
            let index = y * width + x
            guard kept[index], boundary[index] else { continue }
            let observed = rgb(index)
            let matte = backgroundColors.min { distance(observed, $0) < distance(observed, $1) } ?? checkerA
            var foreground: (Double, Double, Double)?
            var bestScore = 0.0
            for radius in 1...5 {
                for dy in -radius...radius { for dx in -radius...radius {
                    if max(abs(dx), abs(dy)) != radius { continue }
                    let nx = x + dx, ny = y + dy
                    if nx < 0 || nx >= width || ny < 0 || ny >= height { continue }
                    let neighbor = ny * width + nx
                    guard kept[neighbor], !boundary[neighbor], alpha(neighbor) > 200 else { continue }
                    let candidate = rgb(neighbor)
                    let score = distance(candidate, matte) / Double(radius)
                    if score > bestScore { bestScore = score; foreground = candidate }
                }}
                if foreground != nil { break }
            }
            guard let foreground else { continue }
            let observedVector = [observed.0 - matte.0, observed.1 - matte.1, observed.2 - matte.2]
            let foregroundVector = [foreground.0 - matte.0, foreground.1 - matte.1, foreground.2 - matte.2]
            let denominator = foregroundVector.reduce(0) { $0 + $1 * $1 }
            guard denominator > 180 else { continue }
            let numerator = zip(observedVector, foregroundVector).reduce(0) { $0 + $1.0 * $1.1 }
            let coverage = max(0.0, min(1.0, numerator / denominator))
            guard coverage < 0.985 else { continue }
            let recovered = (
                (observed.0 - matte.0 * (1 - coverage)) / coverage,
                (observed.1 - matte.1 * (1 - coverage)) / coverage,
                (observed.2 - matte.2 * (1 - coverage)) / coverage
            )
            setPremultiplied(index, recovered, coverage)
        }}
}

var minX = width, minY = height, maxX = -1, maxY = -1
for index in 0..<(width * height) where alpha(index) > 8 {
    let x = index % width; let y = index / width
    minX = min(minX, x); minY = min(minY, y); maxX = max(maxX, x); maxY = max(maxY, y)
}
guard maxX >= minX && maxY >= minY else { fatalError("No foreground detected") }
let padding = 8
let cropX = max(0, minX - padding), cropY = max(0, minY - padding)
let cropWidth = min(width - cropX, maxX - minX + padding * 2 + 1), cropHeight = min(height - cropY, maxY - minY + padding * 2 + 1)
let cropRowSize = cropWidth * pixelSize
var cropped = [UInt8](repeating: 0, count: cropHeight * cropRowSize)
for y in 0..<cropHeight {
    let sourceStart = (cropY + y) * rowSize + cropX * pixelSize
    let targetStart = y * cropRowSize
    cropped.replaceSubrange(targetStart..<(targetStart + cropRowSize), with: pixels[sourceStart..<(sourceStart + cropRowSize)])
}

if outlinePixels > 0 {
    let sourcePixels = cropped
    var stroke = [Bool](repeating: false, count: cropWidth * cropHeight)
    for y in 0..<cropHeight {
        for x in 0..<cropWidth {
            let sourceIndex = y * cropWidth + x
            guard Int(sourcePixels[sourceIndex * pixelSize + 3]) > 8 else { continue }
            for dy in -outlinePixels...outlinePixels {
                for dx in -outlinePixels...outlinePixels where dx * dx + dy * dy <= outlinePixels * outlinePixels {
                    let nx = x + dx, ny = y + dy
                    if nx < 0 || nx >= cropWidth || ny < 0 || ny >= cropHeight { continue }
                    let targetIndex = ny * cropWidth + nx
                    if Int(sourcePixels[targetIndex * pixelSize + 3]) <= 8 { stroke[targetIndex] = true }
                }
            }
        }
    }
    for index in stroke.indices where stroke[index] {
        let offset = index * pixelSize
        cropped[offset] = 0
        cropped[offset + 1] = 0
        cropped[offset + 2] = 0
        cropped[offset + 3] = 255
    }
    for index in 0..<(cropWidth * cropHeight) {
        let offset = index * pixelSize
        let sourceAlpha = Int(sourcePixels[offset + 3])
        guard sourceAlpha > 8 else { continue }
        if stroke[index] {
            cropped[offset] = sourcePixels[offset]
            cropped[offset + 1] = sourcePixels[offset + 1]
            cropped[offset + 2] = sourcePixels[offset + 2]
            cropped[offset + 3] = 255
        }
    }
}
guard let provider = CGDataProvider(data: Data(cropped) as CFData), let output = CGImage(width: cropWidth, height: cropHeight, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: cropRowSize, space: colorSpace, bitmapInfo: bitmapInfo, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent), let destination = CGImageDestinationCreateWithURL(outputURL, UTType.png.identifier as CFString, 1, nil) else { fatalError("Unable to encode output") }
CGImageDestinationAddImage(destination, output, nil)
guard CGImageDestinationFinalize(destination) else { fatalError("Unable to finalize output") }
print("Extracted clean fish: \(cropWidth)x\(cropHeight); background=\(backgroundMode); tolerance=\(tolerance); defringe=\(defringe); outline=\(outlinePixels)px")
