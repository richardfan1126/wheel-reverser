import CoreGraphics

private struct AxisFields {
    let line: CGEventField
    let pixel: CGEventField
    let fixedPoint: CGEventField
}

private let axes = [
    AxisFields(
        line: .scrollWheelEventDeltaAxis1,
        pixel: .scrollWheelEventPointDeltaAxis1,
        fixedPoint: .scrollWheelEventFixedPtDeltaAxis1),
    AxisFields(
        line: .scrollWheelEventDeltaAxis2,
        pixel: .scrollWheelEventPointDeltaAxis2,
        fixedPoint: .scrollWheelEventFixedPtDeltaAxis2),
]

/// Reverses a wheel mouse scroll event in place. Continuous events, which come
/// from trackpads, are left alone.
func reverseWheelScroll(_ event: CGEvent) {
    guard event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 else { return }

    for axis in axes {
        let line = event.getIntegerValueField(axis.line)
        let pixel = event.getIntegerValueField(axis.pixel)
        let fixedPoint = event.getDoubleValueField(axis.fixedPoint)

        // Writing the line delta makes macOS recalculate the other two, so all
        // values are read first and the line delta is written first.
        event.setIntegerValueField(axis.line, value: -line)
        event.setIntegerValueField(axis.pixel, value: -pixel)
        event.setDoubleValueField(axis.fixedPoint, value: -fixedPoint)
    }
}
