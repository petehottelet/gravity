import AppKit
import PDFKit

// Own the sheet placement: PDFKit's print view can add a vertical offset even
// when its NSPrintInfo has zero margins and requests centered, actual-size output.
final class PDFPrintView: NSView {
    private let document: PDFDocument
    private var pageIndex = 0
    private var sheet: NSRect
    private var contentScale: CGFloat = 1

    init(document: PDFDocument, paperSize: NSSize) {
        self.document = document
        sheet = NSRect(origin: .zero, size: paperSize)
        super.init(frame: NSRect(origin: .zero, size: paperSize))
    }

    required init?(coder: NSCoder) { return nil }

    override func knowsPageRange(_ range: NSRangePointer) -> Bool {
        if let info = NSPrintOperation.current?.printInfo {
            sheet = NSRect(origin: .zero, size: info.paperSize)
            setFrameSize(sheet.size)
        }
        range.pointee = NSRange(location: 1, length: document.pageCount)
        return true
    }

    override func rectForPage(_ page: Int) -> NSRect {
        guard page > 0, page <= document.pageCount else { return .zero }
        pageIndex = page - 1
        return sheet
    }

    override func locationOfPrintRect(_ rect: NSRect) -> NSPoint { .zero }

    override func beginDocument() {
        if let info = NSPrintOperation.current?.printInfo {
            contentScale = info.scalingFactor > 0 ? info.scalingFactor : 1
            // Custom pagination applies scale around the sheet center. Keep the
            // system transform at 100% for both saved PDFs and printer output.
            info.scalingFactor = 1
        }
        super.beginDocument()
    }

    override func endDocument() {
        super.endDocument()
        // Preserve the scale when the panel previews or repeats this operation.
        NSPrintOperation.current?.printInfo.scalingFactor = contentScale
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let page = document.page(at: pageIndex),
              let context = NSGraphicsContext.current?.cgContext else { return }
        let pageBounds = page.bounds(for: .cropBox).applying(page.transform(for: .cropBox))
        guard pageBounds.width > 0, pageBounds.height > 0 else { return }
        context.saveGState()
        defer { context.restoreGState() }
        context.clip(to: sheet)
        context.translateBy(x: sheet.midX, y: sheet.midY)
        context.scaleBy(x: contentScale, y: contentScale)
        // Match the sheet orientation without changing the PDF or shrinking it.
        if (pageBounds.width > pageBounds.height) != (sheet.width > sheet.height) {
            context.rotate(by: .pi / 2)
        }
        context.translateBy(x: -pageBounds.midX, y: -pageBounds.midY)
        page.draw(with: .cropBox, to: context)
    }
}
