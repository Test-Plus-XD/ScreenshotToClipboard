// Watches the Desktop and copies each newly saved screenshot to the clipboard.
import AppKit
import UniformTypeIdentifiers

let fileManager = FileManager.default
let desktop = fileManager.urls(for: .desktopDirectory, in: .userDomainMask)[0]
let resourceKeys: Set<URLResourceKey> = [.addedToDirectoryDateKey, .contentTypeKey, .fileResourceIdentifierKey]
let startDate = Date()
var handledFiles = Set<String>()

func log(_ message: String) {
    FileHandle.standardError.write(Data("\(Date()) \(message)\n".utf8))
}

// macOS tags every screenshot file with this attribute.
func isScreenshot(_ file: URL) -> Bool {
    getxattr(file.path, "com.apple.metadata:kMDItemIsScreenCapture", nil, 0, 0, 0) >= 0
}

func copyNewScreenshots() {
    let files: [URL]
    do {
        files = try fileManager.contentsOfDirectory(
            at: desktop, includingPropertiesForKeys: Array(resourceKeys), options: .skipsHiddenFiles)
    } catch {
        log("Cannot read the Desktop: \(error.localizedDescription)")
        return
    }

    var newScreenshots: [(file: URL, type: UTType)] = []
    for file in files {
        guard let values = try? file.resourceValues(forKeys: resourceKeys),
              let addedDate = values.addedToDirectoryDate,
              let type = values.contentType,
              let identifier = values.fileResourceIdentifier,
              addedDate > startDate, addedDate.timeIntervalSinceNow > -15,
              type.conforms(to: .image), isScreenshot(file),
              handledFiles.insert("\(identifier)").inserted
        else { continue }
        newScreenshots.append((file, type))
    }

    // With several displays, the main display's file has the shortest name.
    guard let screenshot = newScreenshots.min(by: {
        $0.file.lastPathComponent.count < $1.file.lastPathComponent.count
    }) else { return }

    let pasteboard = NSPasteboard.general
    if screenshot.type.conforms(to: .png), let data = try? Data(contentsOf: screenshot.file) {
        pasteboard.clearContents()
        pasteboard.setData(data, forType: .png)
    } else if let image = NSImage(contentsOf: screenshot.file) {
        pasteboard.clearContents()
        pasteboard.writeObjects([image])
    } else {
        log("Could not read a new screenshot")
        return
    }
    log("Copied a screenshot to the clipboard")
}

let descriptor = open(desktop.path, O_EVTONLY)
guard descriptor >= 0 else {
    log("Cannot watch the Desktop: \(String(cString: strerror(errno)))")
    exit(1)
}

let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: descriptor, eventMask: .write, queue: .main)
source.setEventHandler {
    copyNewScreenshots()
    // Check once more in case the screenshot attribute arrived after the file did.
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { copyNewScreenshots() }
}
source.resume()

// Reading once at start makes macOS ask for Desktop access now, not at the first screenshot.
copyNewScreenshots()
log("Watching the Desktop")
dispatchMain()
