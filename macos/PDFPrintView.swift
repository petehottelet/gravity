import AppKit
import PDFKit

// Own the sheet placement: PDFKit's print view can add a vertical offset even
// when its NSPrintInfo has zero margins and requests centered, actual-size output.
final class PDFPrintView: NSView {
    private let document: PDFDocument
    private var pageIndex = 0

    init(document: PDFDocument, paperSize: NSSize) {
        self.document = document
        super.init(frame: NSRect(origin: .zero, size: paperSize))
    }

    required init?(coder: NSCoder) { return nil }

    override func knowsPageRange(_ range: NSRangePointer) -> Bool {
        range.pointee = NSRange(location: 1, length: document.pageCount)
        return true
    }

    override func rectForPage(_ page: Int) -> NSRect {
        guard page > 0, page <= document.pageCount,
              let info = NSPrintOperation.current?.printInfo else { return .zero }
        pageIndex = page - 1
        // AppKit applies the user's scale after pagination. Keep the canvas a
        // physical sheet while allowing the PDF content to retain that scale.
        let scale = info.scalingFactor > 0 ? info.scalingFactor : 1
        let size = NSSize(width: info.paperSize.width / scale, height: info.paperSize.height / scale)
        // AppKit has already scaled the view's bounds for printing. Resize the
        // frame in physical points so that scale is not applied a second time.
        setFrameSize(info.paperSize)
        return NSRect(origin: .zero, size: size)
    }

    override func locationOfPrintRect(_ rect: NSRect) -> NSPoint { .zero }

    override func draw(_ dirtyRect: NSRect) {
        guard let page = document.page(at: pageIndex),
              let context = NSGraphicsContext.current?.cgContext else { return }
        let pageBounds = page.bounds(for: .cropBox).applying(page.transform(for: .cropBox))
        guard pageBounds.width > 0, pageBounds.height > 0 else { return }
        context.saveGState()
        defer { context.restoreGState() }
        context.clip(to: bounds)
        context.translateBy(x: bounds.midX, y: bounds.midY)
        // Match the sheet orientation without changing the PDF or shrinking it.
        if (pageBounds.width > pageBounds.height) != (bounds.width > bounds.height) {
            context.rotate(by: .pi / 2)
        }
        context.translateBy(x: -pageBounds.midX, y: -pageBounds.midY)
        page.draw(with: .cropBox, to: context)
    }
}
