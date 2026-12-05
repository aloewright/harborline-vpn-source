//
//  GoCrashCapture.swift
//  NetBird
//

import Foundation

/// Keeps the Go runtime's crash output around after the process is gone.
///
/// The Go runtime writes panic messages and fatal-error goroutine dumps to fd 2
/// right before it aborts the process. Neither the main app nor the network
/// extension keeps stderr anywhere, and the resulting SIGABRT crash report stops
/// at the Go stack switch (`runtime.asmcgocall`) without the panicking Go frames —
/// so after a crash this file is the only place the panic reason can be recovered
/// from. `redirect()` points fd 2 at "netbird.err" in the app group container,
/// next to logfile.log, where the debug bundle generator already picks it up
/// (see BundleGenerator.addLogfile in netbird-core).
///
/// Both processes append to the same file. Nothing forwards it anywhere: it
/// leaves the device only inside a debug bundle the user chooses to share.
public enum GoCrashCapture {
    private static let fileName = "netbird.err"
    private static let maxFileSize: UInt64 = 5 * 1024 * 1024

    private static var fileURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: GlobalConstants.userPreferencesSuiteName)?
            .appendingPathComponent(fileName)
    }

    private static let redirectOnce: Void = {
        guard let errLogURL = fileURL else {
            AppLogger.shared.log("stderr redirect: app group container unavailable")
            return
        }

        let fd = open(errLogURL.path, O_WRONLY | O_CREAT | O_APPEND, 0o644)
        guard fd >= 0 else {
            AppLogger.shared.log("stderr redirect: failed to open \(errLogURL.path), errno=\(errno)")
            return
        }

        var info = stat()
        if fstat(fd, &info) == 0, info.st_size > 0 {
            let size = UInt64(info.st_size)
            // Surface a previous session's crash output before appending to it.
            AppLogger.shared.log("stderr redirect: netbird.err has \(size) bytes from a previous session (possible crash dump)")
            // Cap growth across sessions once it grows beyond 5 MB. Truncate in place
            // rather than unlinking: the other process may hold fd 2 on this inode, and
            // unlinking would send its future writes into an orphan nobody can read.
            if size > maxFileSize {
                AppLogger.shared.log("stderr redirect: netbird.err exceeds 5 MB cap, truncating")
                if ftruncate(fd, 0) != 0 {
                    AppLogger.shared.log("stderr redirect: failed to truncate netbird.err, errno=\(errno)")
                }
            }
        }

        dup2(fd, STDERR_FILENO)
        if fd != STDERR_FILENO {
            close(fd)
        }

        let marker = "\n=== stderr redirect active pid=\(getpid()) at \(ISO8601DateFormatter().string(from: Date())) ===\n"
        marker.withCString { _ = write(STDERR_FILENO, $0, strlen($0)) }
        AppLogger.shared.log("stderr redirect: fd 2 -> netbird.err in app group container")
    }()

    /// Redirects this process's stderr into netbird.err. Safe to call repeatedly;
    /// only the first call has an effect. Must run before any Go SDK call so a
    /// panic during startup is captured too.
    public static func redirect() {
        _ = redirectOnce
    }
}
