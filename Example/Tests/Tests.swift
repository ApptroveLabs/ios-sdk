import XCTest
@testable import trackier_ios_sdk

class Tests: XCTestCase {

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

    func testPerformanceExample() {
        // This is an example of a performance test case.
        self.measure() {
            // Put the code you want to measure the time of here.
        }
    }

    // AFF-2 Phase 2b (P2b-5b): Utils.extractClipboardToken, the pure helper backing
    // TrackierSDKInstance's single-shot pasteboard read in trackInstall().

    func testExtractClipboardToken_withMatchingPrefix_returnsWsid() {
        XCTAssertEqual(Utils.extractClipboardToken(from: "ATCB:abc123"), "abc123")
    }

    func testExtractClipboardToken_withoutPrefix_returnsEmpty() {
        XCTAssertEqual(Utils.extractClipboardToken(from: "some unrelated text the user copied"), "")
    }

    func testExtractClipboardToken_withNil_returnsEmpty() {
        XCTAssertEqual(Utils.extractClipboardToken(from: nil), "")
    }

    func testExtractClipboardToken_withEmptyString_returnsEmpty() {
        XCTAssertEqual(Utils.extractClipboardToken(from: ""), "")
    }

    func testExtractClipboardToken_withPrefixOnly_returnsEmptyWsid() {
        // Prefix present but no token after it — still "matches" (not unrelated content), yields "".
        XCTAssertEqual(Utils.extractClipboardToken(from: "ATCB:"), "")
    }

    // AFF-2 Phase 2b (P2b-5b): TrackierSDKConfig.setClipboardMatchEnabled default-off gate (AFF2-D4).

    func testClipboardMatchEnabled_defaultsToFalse() {
        let config = TrackierSDKConfig(appToken: "token", env: TrackierSDKConfig.ENV_DEVELOPMENT)
        XCTAssertFalse(config.isClipboardMatchEnabled())
    }

    func testClipboardMatchEnabled_reflectsExplicitOptIn() {
        let config = TrackierSDKConfig(appToken: "token", env: TrackierSDKConfig.ENV_DEVELOPMENT)
        config.setClipboardMatchEnabled(true)
        XCTAssertTrue(config.isClipboardMatchEnabled())
    }

    // AFF-2 Phase 2b (P2b-5b): TrackierWorkRequest emits clipboardToken on every install payload
    // (unconditional-emit style, matching the other optional fields in getData()).

    func testWorkRequestGetData_includesClipboardToken() {
        let wrk = TrackierWorkRequest(kind: TrackierWorkRequest.KIND_INSTALL, appToken: "token", mode: TrackierSDKConfig.ENV_DEVELOPMENT)
        wrk.clipboardToken = "wsid-123"
        let data = wrk.getData()
        XCTAssertEqual(data["clipboardToken"] as? String, "wsid-123")
    }

    func testWorkRequestGetData_clipboardTokenDefaultsEmpty() {
        let wrk = TrackierWorkRequest(kind: TrackierWorkRequest.KIND_INSTALL, appToken: "token", mode: TrackierSDKConfig.ENV_DEVELOPMENT)
        let data = wrk.getData()
        XCTAssertEqual(data["clipboardToken"] as? String, "")
    }

}
