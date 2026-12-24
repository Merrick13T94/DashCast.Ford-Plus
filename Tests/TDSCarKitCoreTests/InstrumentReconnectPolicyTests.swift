import XCTest
@testable import TDSCarKitCore

final class InstrumentReconnectPolicyTests: XCTestCase {
    func testStandardBackoffSequenceAndLimit() {
        let policy = InstrumentReconnectPolicy.standard
        XCTAssertEqual(policy.maximumAttempts, 3)
        XCTAssertEqual(policy.stableConnectionDuration, 30)
        XCTAssertEqual(policy.delay(forAttempt: 1), 2)
        XCTAssertEqual(policy.delay(forAttempt: 2), 5)
        XCTAssertEqual(policy.delay(forAttempt: 3), 10)
        XCTAssertNil(policy.delay(forAttempt: 0))
        XCTAssertNil(policy.delay(forAttempt: 4))
    }

    func testDelayListIsClampedAndLastValueIsReused() {
        let policy = InstrumentReconnectPolicy(maximumAttempts: 4, delays: [1.5], stableConnectionDuration: 10)
        XCTAssertEqual(policy.delay(forAttempt: 1), 1.5)
        XCTAssertEqual(policy.delay(forAttempt: 4), 1.5)
        let empty = InstrumentReconnectPolicy(maximumAttempts: 1, delays: [], stableConnectionDuration: 0)
        XCTAssertEqual(empty.delay(forAttempt: 1), 0)
    }

    func testNegativeConfigurationIsClamped() {
        let policy = InstrumentReconnectPolicy(maximumAttempts: -1, delays: [-3, 2], stableConnectionDuration: -5)
        XCTAssertEqual(policy.maximumAttempts, 0)
        XCTAssertEqual(policy.stableConnectionDuration, 0)
        XCTAssertEqual(policy.delays, [0, 2])
        XCTAssertNil(policy.delay(forAttempt: 1))
    }
}
