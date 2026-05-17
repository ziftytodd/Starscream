//////////////////////////////////////////////////////////////////////////////////////////////////
//
//  StarscreamTests.swift
//  StarscreamTests
//
//  Created by Austin Cherry on 9/25/14.
//  Copyright © 2014 Vluxe. All rights reserved.
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//////////////////////////////////////////////////////////////////////////////////////////////////

import XCTest
@testable import Starscream

class StarscreamTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    func testExample() {
        // This is an example of a functional test case.
        XCTAssert(true, "Pass")
    }

    func testWaitingErrorIsPropagatedAsWebSocketError() {
        let expectedError = NSError(domain: "StarscreamTests", code: 1001)
        let engine = WSEngine(transport: MockTransport(server: MockServer()))
        let delegate = CapturingEngineDelegate()
        engine.register(delegate: delegate)

        engine.connectionChanged(state: .waiting(expectedError))

        guard case .error(let error)? = delegate.events.last else {
            return XCTFail("Expected waiting error to be emitted as a WebSocket error")
        }
        XCTAssertEqual((error as NSError?)?.domain, expectedError.domain)
        XCTAssertEqual((error as NSError?)?.code, expectedError.code)
    }

    func testPeerClosedErrorIsPropagatedOnPeerClosedEvent() {
        let expectedError = NSError(domain: "StarscreamTests", code: 1002)
        let engine = WSEngine(transport: MockTransport(server: MockServer()))
        let delegate = CapturingEngineDelegate()
        engine.register(delegate: delegate)

        engine.connectionChanged(state: .peerClosed(expectedError))

        guard case .peerClosed(let error)? = delegate.events.last else {
            return XCTFail("Expected peer closed event")
        }
        XCTAssertEqual((error as NSError?)?.domain, expectedError.domain)
        XCTAssertEqual((error as NSError?)?.code, expectedError.code)
    }
    
    func testPerformanceExample() {
        // This is an example of a performance test case.
        self.measure() {
            // Put the code you want to measure the time of here.
        }
    }
    
}

private final class CapturingEngineDelegate: EngineDelegate {
    var events = [WebSocketEvent]()

    func didReceive(event: WebSocketEvent) {
        events.append(event)
    }
}
