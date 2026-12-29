import CoreGraphics
import Foundation

struct Deltas: Equatable {
    var line: Int64
    var pixel: Int64
    var fixedPoint: Double
}

func makeEvent(vertical: Deltas, horizontal: Deltas, continuous: Bool) -> CGEvent {
    let event = CGEvent(
        scrollWheelEvent2Source: nil, units: .line, wheelCount: 2, wheel1: 0, wheel2: 0, wheel3: 0)!
    event.setIntegerValueField(.scrollWheelEventIsContinuous, value: continuous ? 1 : 0)
    event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: vertical.line)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: vertical.pixel)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: vertical.fixedPoint)
    event.setIntegerValueField(.scrollWheelEventDeltaAxis2, value: horizontal.line)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: horizontal.pixel)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2, value: horizontal.fixedPoint)
    return event
}

func verticalDeltas(_ event: CGEvent) -> Deltas {
    Deltas(
        line: event.getIntegerValueField(.scrollWheelEventDeltaAxis1),
        pixel: event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1),
        fixedPoint: event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1))
}

func horizontalDeltas(_ event: CGEvent) -> Deltas {
    Deltas(
        line: event.getIntegerValueField(.scrollWheelEventDeltaAxis2),
        pixel: event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2),
        fixedPoint: event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2))
}

var failures = 0

@MainActor func check(
    _ name: String, vertical: Deltas, horizontal: Deltas, continuous: Bool = false,
    expectVertical: Deltas, expectHorizontal: Deltas
) {
    let event = makeEvent(vertical: vertical, horizontal: horizontal, continuous: continuous)
    // Guards against a setup that never held the intended values.
    let setUp = verticalDeltas(event) == vertical && horizontalDeltas(event) == horizontal
    reverseWheelScroll(event)
    let actual = (verticalDeltas(event), horizontalDeltas(event))
    if setUp && actual == (expectVertical, expectHorizontal) {
        print("ok    \(name)")
    } else {
        failures += 1
        print("FAIL  \(name): setup valid: \(setUp), got \(actual)")
    }
}

let zero = Deltas(line: 0, pixel: 0, fixedPoint: 0)

check(
    "vertical", vertical: Deltas(line: 1, pixel: 10, fixedPoint: 1), horizontal: zero,
    expectVertical: Deltas(line: -1, pixel: -10, fixedPoint: -1), expectHorizontal: zero)
check(
    "horizontal", vertical: zero, horizontal: Deltas(line: -2, pixel: -20, fixedPoint: -2),
    expectVertical: zero, expectHorizontal: Deltas(line: 2, pixel: 20, fixedPoint: 2))
check(
    "both axes, unequal magnitudes", vertical: Deltas(line: 3, pixel: 77, fixedPoint: 2.5),
    horizontal: Deltas(line: -4, pixel: -9, fixedPoint: -0.25),
    expectVertical: Deltas(line: -3, pixel: -77, fixedPoint: -2.5),
    expectHorizontal: Deltas(line: 4, pixel: 9, fixedPoint: 0.25))
check(
    "fraction with zero line delta", vertical: Deltas(line: 0, pixel: 1, fixedPoint: 0.125),
    horizontal: zero,
    expectVertical: Deltas(line: 0, pixel: -1, fixedPoint: -0.125), expectHorizontal: zero)
check("zero", vertical: zero, horizontal: zero, expectVertical: zero, expectHorizontal: zero)
check(
    "continuous is unchanged", vertical: Deltas(line: 3, pixel: 77, fixedPoint: 2.5),
    horizontal: Deltas(line: -4, pixel: -9, fixedPoint: -0.25), continuous: true,
    expectVertical: Deltas(line: 3, pixel: 77, fixedPoint: 2.5),
    expectHorizontal: Deltas(line: -4, pixel: -9, fixedPoint: -0.25))

print(failures == 0 ? "All tests passed" : "\(failures) test(s) failed")
exit(failures == 0 ? 0 : 1)
