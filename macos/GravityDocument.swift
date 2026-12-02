import AppKit
import PDFKit

@objc(GravityDocument)
final class GravityDocument: NSDocument {
    var model = PDFModel()
    private var preservedData: Data?
    private var password: String?

    override init() {
        super.init()
        fileType = "com.adobe.pdf"
        hasUndoManager = true
        undoManager?.levelsOfUndo = 100
    }

    override class var autosavesInPlace: Bool { false }

    override func read(from data: Data, ofType typeName: String) throws {
        do { model = try PDFModel(data: data) }
        catch PDFError.locked {
            let alert = NSAlert()
            alert.messageText = "Password required"
            alert.informativeText = "Enter the password to open this PDF."
            let input = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
            alert.accessoryView = input
            alert.addButton(withTitle: "Open")
            alert.addButton(withTitle: "Cancel")
            alert.window.initialFirstResponder = input
            guard alert.runModal() == .alertFirstButtonReturn else { throw CocoaError(.userCancelled) }
            password = input.stringValue
            model = try PDFModel(data: data, password: password)
        }
        preservedData = data
    }

    override func data(ofType typeName: String) throws -> Data {
        // These bytes describe the current snapshot, even after undoing a saved edit.
        // Preserve them byte for byte, including signatures, until the next edit.
        if let preservedData = preservedData { return preservedData }
        return try model.data()
    }

    override func makeWindowControllers() {
        addWindowController(DocumentWindow(document: self))
    }

    override func updateChangeCount(_ change: NSDocument.ChangeType) {
        super.updateChangeCount(change)
        for case let controller as DocumentWindow in windowControllers { controller.updateDocumentStatus() }
    }

    @discardableResult
    func edit(_ name: String, operation: () throws -> Void) -> Bool {
        do {
            let beforeModel = model
            let beforeRevision = model.revision
            let snapshot = try preservedData ?? model.data()
            do { try operation() }
            catch {
                model = try PDFModel(data: snapshot, password: password)
                refresh()
                throw error
            }
            if model === beforeModel && model.revision == beforeRevision { return true }
            preservedData = nil
            // NSDocument tracks change counts from its undo manager's groups.
            // Start a group only after an actual edit, including outside the app event loop.
            let ownsGroup = undoManager?.groupingLevel == 0
            if ownsGroup { undoManager?.beginUndoGrouping() }
            undoManager?.registerUndo(withTarget: self) { $0.restore(snapshot, name: name) }
            undoManager?.setActionName(name)
            if ownsGroup { undoManager?.endUndoGrouping() }
            refresh()
            return true
        } catch { presentError(error); return false }
    }

    private func restore(_ data: Data, name: String) {
        do {
            let inverse = try preservedData ?? model.data()
            model = try PDFModel(data: data, password: password)
            preservedData = data
            undoManager?.registerUndo(withTarget: self) { $0.restore(inverse, name: name) }
            undoManager?.setActionName(name)
            refresh()
        } catch { presentError(error) }
    }

    private func refresh() {
        for case let controller as DocumentWindow in windowControllers { controller.refresh() }
    }

    override func printOperation(withSettings printSettings: [NSPrintInfo.AttributeKey: Any]) throws -> NSPrintOperation {
        guard model.pdf.allowsPrinting else { throw PDFError.readOnly }
        // Job destinations and page ranges must not become document defaults.
        let jobInfo = printInfo.copy() as! NSPrintInfo
        var overrides = printSettings
        let scaling = overrides.removeValue(forKey: .scalingFactor) as? NSNumber
        jobInfo.dictionary().addEntries(from: overrides)
        // The setter also updates the native print settings. Replacing only the
        // dictionary entry reports the new scale but still renders at 100%.
        if let scaling = scaling { jobInfo.scalingFactor = CGFloat(truncating: scaling) }
        // The PDF already includes its margins. Center on the physical sheet and
        // clip at actual size; leave explicitly requested print scaling intact.
        jobInfo.topMargin = 0
        jobInfo.bottomMargin = 0
        jobInfo.leftMargin = 0
        jobInfo.rightMargin = 0
        jobInfo.isHorizontallyCentered = true
        jobInfo.isVerticallyCentered = true
        jobInfo.horizontalPagination = .clip
        jobInfo.verticalPagination = .clip
        return NSPrintOperation(view: PDFPrintView(document: model.pdf, paperSize: jobInfo.paperSize), printInfo: jobInfo)
    }
}
