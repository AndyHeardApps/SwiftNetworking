import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct `Transfer progress` {

        @Test
        func `fractionCompleted is zero when both totals are zero`() {

            let progress = TransferProgress()

            #expect(progress.fractionCompleted == 0)
        }

        @Test
        func `fractionCompleted from download only`() {

            let progress = TransferProgress(
                bytesReceived: 50,
                totalBytesExpected: 100
            )

            #expect(progress.fractionCompleted == 0.5)
        }

        @Test
        func `fractionCompleted from upload only`() {

            let progress = TransferProgress(
                bytesSent: 25,
                totalBytesToSend: 100
            )

            #expect(progress.fractionCompleted == 0.25)
        }

        @Test
        func `fractionCompleted combined upload and download`() {

            let progress = TransferProgress(
                bytesSent: 50,
                totalBytesToSend: 100,
                bytesReceived: 30,
                totalBytesExpected: 100
            )

            #expect(progress.fractionCompleted == 0.4)
        }

        @Test
        func `fractionCompleted is zero when bytes transferred but total is unknown`() {

            let progress = TransferProgress(
                bytesReceived: 100,
                totalBytesExpected: 0
            )

            #expect(progress.fractionCompleted == 0)
        }
    }
}
