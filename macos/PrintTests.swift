import AppKit
import PDFKit

enum PrintTests {
    private struct Fixture {
        let name: String
        let size: CGSize
        var rotation = 0
        var cropBox: CGRect?
        var markWidth: CGFloat = 144
        var annotationOnly = false
    }

    private static let paper = NSSize(width: 612, height: 792)

    static func run(check: (Bool, String) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("GravityPrintTests-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        // Distinct, nonsquare marks identify pages and expose changes in either axis.
        let fixtures = [
            Fixture(name: "Letter", size: paper),
            Fixture(name: "small page", size: CGSize(width: 360, height: 480), markWidth: 120),
            Fixture(name: "oversized page", size: CGSize(width: 900, height: 1200), markWidth: 168),
            Fixture(name: "landscape", size: CGSize(width: 792, height: 612), markWidth: 132),
            Fixture(name: "rotated page", size: paper, rotation: 90, markWidth: 156),
            Fixture(name: "offset crop box", size: CGSize(width: 800, height: 1000),
                    cropBox: CGRect(x: 60, y: 140, width: 360, height: 480), markWidth: 180),
            Fixture(name: "printable annotation", size: paper, annotationOnly: true)
        ]
        for (index, fixture) in fixtures.enumerated() {
            try printAndMeasure([fixture], expected: [fixture], name: fixture.name,
                                url: folder.appendingPathComponent("single-\(index).pdf"), check: check)
        }
        try printAndMeasure(fixtures, expected: fixtures, name: "mixed pages",
                            url: folder.appendingPathComponent("mixed.pdf"), check: check)
        try printAndMeasure(fixtures, expected: Array(fixtures[1...2]), name: "page range",
                            url: folder.appendingPathComponent("range.pdf"),
                            settings: [.allPages: false, .firstPage: 2, .lastPage: 3], check: check)
        try printAndMeasure([fixtures[0]], expected: [fixtures[0]], name: "explicit half scale",
                            url: folder.appendingPathComponent("scaled.pdf"), scale: 0.5, check: check)
        try printAndMeasure([fixtures[0]], expected: [fixtures[0]], name: "explicit enlarged scale",
                            url: folder.appendingPathComponent("enlarged.pdf"), scale: 1.5, check: check)
    }

    private static func printAndMeasure(_ fixtures: [Fixture], expected: [Fixture], name: String, url: URL,
                                        settings: [NSPrintInfo.AttributeKey: Any] = [:], scale: CGFloat = 1,
                                        check: (Bool, String) throws -> Void) throws {
        let original = try makePDF(fixtures)
        let document = GravityDocument()
        try document.read(from: original, ofType: "com.adobe.pdf")
        defer { document.close() }
        let originalGeometry = fixtures.indices.map { index -> (CGRect, CGRect, Int) in
            let page = document.model.pdf.page(at: index)!
            return (page.bounds(for: .mediaBox), page.bounds(for: .cropBox), page.rotation)
        }

        let defaults = NSPrintInfo(dictionary: [:])
        defaults.orientation = .portrait
        defaults.paperSize = NSSize(width: 595, height: 842)
        defaults.topMargin = 17
        defaults.bottomMargin = 43
        defaults.leftMargin = 61
        defaults.rightMargin = 11
        defaults.isHorizontallyCentered = false
        defaults.isVerticallyCentered = false
        defaults.horizontalPagination = .fit
        defaults.verticalPagination = .fit
        defaults.scalingFactor = 1
        // Even a regression that ignores incoming settings starts with a canceled job.
        defaults.jobDisposition = .cancel
        defaults.dictionary().removeObject(forKey: NSPrintInfo.AttributeKey.jobSavingURL)
        document.printInfo = defaults

        var jobSettings: [NSPrintInfo.AttributeKey: Any] = [
            .jobDisposition: NSPrintInfo.JobDisposition.save.rawValue,
            .jobSavingURL: url,
            .paperSize: NSValue(size: paper),
            .scalingFactor: scale,
            .allPages: true
        ]
        jobSettings.merge(settings) { _, incoming in incoming }
        let operation = try document.printOperation(withSettings: jobSettings)
        operation.showsPrintPanel = false
        operation.showsProgressPanel = false
        // Fail before running unless this operation can only write the fixture file.
        guard operation.printInfo.jobDisposition == .save,
              operation.printInfo.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] as? URL == url else {
            throw NSError(domain: "GravityTests", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "\(name): print output must target its temporary PDF"])
        }
        try check(operation.run(), "\(name): printing to PDF completes")
        try check(operation.printInfo.scalingFactor == scale, "\(name): printing preserves the requested panel scale")
        guard let output = PDFDocument(url: url) else { throw PDFError.invalid }
        try check(output.pageCount == expected.count, "\(name): printed page count matches the requested range")
        for (index, fixture) in expected.enumerated() {
            guard let page = output.page(at: index) else { throw PDFError.invalid }
            let measured = try measure(page)
            let dimensions = [measured.paper.width, measured.paper.height].sorted()
            try check(abs(dimensions[0] - paper.width) <= 1 && abs(dimensions[1] - paper.height) <= 1,
                      "\(name) page \(index + 1): requested paper size is preserved")
            let mark = [measured.mark.width, measured.mark.height].sorted()
            try check(abs(mark[0] - 72 * scale) <= 1 && abs(mark[1] - fixture.markWidth * scale) <= 1,
                      "\(name) page \(index + 1): measurement mark keeps the requested physical size (mark \(measured.mark), scale \(scale))")
            try check(abs(measured.mark.midX - measured.paper.width / 2) <= 1 &&
                      abs(measured.mark.midY - measured.paper.height / 2) <= 1,
                      "\(name) page \(index + 1): content is centered on the physical sheet (mark \(measured.mark), paper \(measured.paper), margins \(operation.printInfo.leftMargin),\(operation.printInfo.rightMargin),\(operation.printInfo.topMargin),\(operation.printInfo.bottomMargin))")
        }

        let after = try document.data(ofType: "com.adobe.pdf")
        let geometryUnchanged = document.model.pdf.pageCount == originalGeometry.count &&
            originalGeometry.enumerated().allSatisfy { index, geometry in
                guard let page = document.model.pdf.page(at: index) else { return false }
                return page.bounds(for: .mediaBox) == geometry.0 && page.bounds(for: .cropBox) == geometry.1 &&
                    page.rotation == geometry.2
            }
        try check(after == original && geometryUnchanged && !document.isDocumentEdited && document.model.revision == 0,
                  "\(name): printing preserves source bytes, page geometry, and clean state")
        try check(document.printInfo.paperSize == NSSize(width: 595, height: 842) &&
                  document.printInfo.topMargin == 17 && document.printInfo.bottomMargin == 43 &&
                  document.printInfo.leftMargin == 61 && document.printInfo.rightMargin == 11 &&
                  document.printInfo.horizontalPagination == .fit && document.printInfo.verticalPagination == .fit &&
                  !document.printInfo.isHorizontallyCentered && !document.printInfo.isVerticallyCentered &&
                  document.printInfo.scalingFactor == 1,
                  "\(name): job layout does not overwrite document print settings")
        // Construct, but never run, a subsequent operation without job overrides.
        let following = try document.printOperation(withSettings: [:])
        try check(following.printInfo.jobDisposition == .cancel &&
                  following.printInfo.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] == nil &&
                  following.printInfo.paperSize == defaults.paperSize && following.printInfo.scalingFactor == 1,
                  "\(name): later jobs do not inherit the previous output destination or scale")
    }

    private static func makePDF(_ fixtures: [Fixture]) throws -> Data {
        let document = PDFDocument()
        for fixture in fixtures {
            let data = NSMutableData()
            var media = CGRect(origin: .zero, size: fixture.size)
            guard let consumer = CGDataConsumer(data: data as CFMutableData),
                  let context = CGContext(consumer: consumer, mediaBox: &media, nil) else { throw PDFError.write }
            context.beginPDFPage(nil)
            let visible = fixture.cropBox ?? media
            context.setFillColor(gray: 0, alpha: 1)
            let mark = CGRect(x: visible.midX - fixture.markWidth / 2, y: visible.midY - 36,
                              width: fixture.markWidth, height: 72)
            if !fixture.annotationOnly { context.fill(mark) }
            context.endPDFPage()
            context.closePDF()
            guard let source = PDFDocument(data: data as Data), let page = source.page(at: 0) else { throw PDFError.invalid }
            if let cropBox = fixture.cropBox { page.setBounds(cropBox, for: .cropBox) }
            page.rotation = fixture.rotation
            if fixture.annotationOnly {
                let annotation = PDFAnnotation(bounds: mark, forType: .square, withProperties: nil)
                annotation.interiorColor = .black
                annotation.color = .clear
                let border = PDFBorder()
                border.lineWidth = 0
                annotation.border = border
                annotation.shouldPrint = true
                page.addAnnotation(annotation)
            }
            document.insert(page, at: document.pageCount)
        }
        guard var data = document.dataRepresentation() else { throw PDFError.write }
        data.append(Data("\n% Original print fixture\n".utf8))
        return data
    }

    private static func measure(_ page: PDFPage) throws -> (paper: CGSize, mark: CGRect) {
        guard let reference = page.pageRef else { throw PDFError.invalid }
        let media = reference.getBoxRect(.mediaBox)
        let rotated = abs(reference.rotationAngle) % 180 == 90
        let size = rotated ? CGSize(width: media.height, height: media.width) : media.size
        let width = Int(size.width.rounded())
        let height = Int(size.height.rounded())
        guard width > 0, height > 0,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue),
              let pixels = context.data else { throw PDFError.write }
        // One pixel per point. Never fit a thumbnail into a fixed-size bitmap:
        // that would hide the printing regression this measurement must detect.
        let bounds = CGRect(origin: .zero, size: size)
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(bounds)
        context.setShouldAntialias(false)
        context.concatenate(reference.getDrawingTransform(.mediaBox, rect: bounds, rotate: 0, preserveAspectRatio: true))
        context.drawPDFPage(reference)
        let bytes = pixels.assumingMemoryBound(to: UInt8.self)
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where bytes[y * context.bytesPerRow + x] < 128 {
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY else { throw PDFError.invalid }
        return (size, CGRect(x: CGFloat(minX), y: CGFloat(minY), width: CGFloat(maxX - minX + 1), height: CGFloat(maxY - minY + 1)))
    }
}
