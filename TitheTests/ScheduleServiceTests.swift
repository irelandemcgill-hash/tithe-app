import XCTest
import DeviceActivity
@testable import Tithe

// MARK: - MockDeviceActivityCenter

final class MockDeviceActivityCenter: DeviceActivityCenterProtocol {
    var startMonitoringCallCount = 0
    var startMonitoringActivities: [DeviceActivityName] = []
    var stopMonitoringCallCount = 0
    var stopMonitoringActivities: [[DeviceActivityName]] = []
    var shouldThrowExcessiveActivities = false

    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        startMonitoringCallCount += 1
        startMonitoringActivities.append(activity)
        if shouldThrowExcessiveActivities {
            throw DeviceActivityCenter.MonitoringError.excessiveActivities
        }
    }

    func stopMonitoring(_ activities: [DeviceActivityName]) {
        stopMonitoringCallCount += 1
        stopMonitoringActivities.append(activities)
    }
}

// MARK: - ScheduleServiceTests

final class ScheduleServiceTests: XCTestCase {

    var service: ScheduleService!
    var mockCenter: MockDeviceActivityCenter!

    override func setUp() {
        super.setUp()
        mockCenter = MockDeviceActivityCenter()
        service = ScheduleService(center: mockCenter)
    }

    override func tearDown() {
        // Clean up any AppGroup keys written during tests
        let defaults = AppGroup.defaults
        defaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix(AppGroup.Keys.schedulePrefix) }
            .forEach { defaults.removeObject(forKey: $0) }
        service = nil
        mockCenter = nil
        super.tearDown()
    }

    // MARK: - Test 1: Schedule Creation

    func testScheduleCreation() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 30))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 2, // Monday
            startTime: startTime,
            endTime: endTime
        )

        XCTAssertEqual(schedule.dayOfWeek, 2)
        XCTAssertEqual(schedule.startTime, startTime)
        XCTAssertEqual(schedule.endTime, endTime)
        XCTAssertNil(schedule.appSelectionData)
        XCTAssertNil(schedule.redirectMethod)
        XCTAssertEqual(schedule.redirectAmount, 0)
        XCTAssertTrue(schedule.isEnabled)
    }

    // MARK: - Test 2: Per-Schedule Config

    func testPerScheduleConfig() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 3,
            startTime: startTime,
            endTime: endTime
        )
        let testData = "test-apps".data(using: .utf8)!
        schedule.appSelectionData = testData
        schedule.redirectMethod = "future"
        schedule.redirectAmount = 5.0

        service.register(schedule)

        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        let readData = defaults.data(forKey: "\(prefix)\(uuid).appsData")
        XCTAssertEqual(readData, testData)

        let readMethod = defaults.string(forKey: "\(prefix)\(uuid).redirectMethod")
        XCTAssertEqual(readMethod, "future")

        let readAmount = defaults.double(forKey: "\(prefix)\(uuid).redirectAmount")
        XCTAssertEqual(readAmount, 5.0)
    }

    // MARK: - Test 3: Weekly Schedule Components

    func testWeeklyScheduleComponents() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 14, minute: 30))!
        let endTime = calendar.date(from: DateComponents(hour: 15, minute: 45))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 4, // Wednesday
            startTime: startTime,
            endTime: endTime
        )

        let deviceSchedule = service.makeWeeklySchedule(for: schedule)

        // intervalStart should have weekday, hour, minute only
        XCTAssertEqual(deviceSchedule.intervalStart.weekday, 4)
        XCTAssertEqual(deviceSchedule.intervalStart.hour, 14)
        XCTAssertEqual(deviceSchedule.intervalStart.minute, 30)
        XCTAssertNil(deviceSchedule.intervalStart.year)
        XCTAssertNil(deviceSchedule.intervalStart.month)
        XCTAssertNil(deviceSchedule.intervalStart.day)

        // intervalEnd should have weekday, hour, minute only
        XCTAssertEqual(deviceSchedule.intervalEnd.weekday, 4)
        XCTAssertEqual(deviceSchedule.intervalEnd.hour, 15)
        XCTAssertEqual(deviceSchedule.intervalEnd.minute, 45)

        XCTAssertTrue(deviceSchedule.repeats)
    }

    // MARK: - Test 4: SessionSource Enum

    func testQuickFocusAdHoc() {
        XCTAssertEqual(SessionSource.adHoc.rawValue, "adHoc")
        XCTAssertEqual(SessionSource.preset.rawValue, "preset")
        XCTAssertEqual(SessionSource.scheduled.rawValue, "scheduled")
        XCTAssertEqual(SessionSource.calendar.rawValue, "calendar")

        // Verify exactly 4 cases by exhaustive switch
        let source: SessionSource = .adHoc
        switch source {
        case .adHoc, .preset, .scheduled, .calendar:
            break // All cases covered — compiler enforces exhaustiveness
        }
    }

    // MARK: - Test 5: reRegisterAll Idempotent

    func testReRegisterAllIsIdempotent() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 2,
            startTime: startTime,
            endTime: endTime
        )
        schedule.isEnabled = true

        service.reRegisterAll(schedules: [schedule])
        service.reRegisterAll(schedules: [schedule])

        // startMonitoring called twice (replace, not additive)
        XCTAssertEqual(mockCenter.startMonitoringCallCount, 2)

        // Also verify no crash from excessiveActivities
        mockCenter.shouldThrowExcessiveActivities = true
        service.reRegisterAll(schedules: [schedule])
        // Should not crash — excessiveActivities caught and logged
        XCTAssertEqual(mockCenter.startMonitoringCallCount, 3)
    }

    // MARK: - Test 6: Disabled Schedule Stops Monitoring

    func testDisabledScheduleStopsMonitoring() {
        let calendar = Calendar.current
        let startTime = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let endTime = calendar.date(from: DateComponents(hour: 10, minute: 0))!
        let schedule = SchemaV4.FocusSchedule(
            dayOfWeek: 5,
            startTime: startTime,
            endTime: endTime
        )
        schedule.isEnabled = false

        service.reRegisterAll(schedules: [schedule])

        XCTAssertEqual(mockCenter.startMonitoringCallCount, 0)
        XCTAssertEqual(mockCenter.stopMonitoringCallCount, 1)
    }
}
