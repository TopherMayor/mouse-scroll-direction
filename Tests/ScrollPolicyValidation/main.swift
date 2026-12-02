import MouseScrollDirectionCore

func check(_ condition: @autoclosure () -> Bool, _ message: String) {
    precondition(condition(), "FAIL: \(message)")
    print("PASS: \(message)")
}

// ScrollPolicy persists `reverseMouse` in UserDefaults; restore the prior value afterwards.
let policy = ScrollPolicy()
let originalReverseMouse = policy.reverseMouse

policy.reverseMouse = true
check(policy.shouldReverse(.mouse), "mouse reverses when reverseMouse is on")
check(!policy.shouldReverse(.trackpad), "trackpad stays natural when reverseMouse is on")
check(!policy.shouldReverse(.unknown), "unknown device stays untouched when reverseMouse is on")

policy.reverseMouse = false
check(!policy.shouldReverse(.mouse), "mouse stays natural when reverseMouse is off")
check(!policy.shouldReverse(.trackpad), "trackpad stays natural when reverseMouse is off")
check(!policy.shouldReverse(.unknown), "unknown device stays untouched when reverseMouse is off")

policy.reverseMouse = originalReverseMouse

check(ScrollDeltas(vertical: 3, horizontal: -2) == ScrollDeltas(vertical: 3, horizontal: -2), "scroll deltas compare by value")

var classifier = ScrollDeviceClassifier()
check(classifier.classify(isContinuous: false, hasPhase: false, hasMomentum: false, scrollCount: 0) == .mouse, "ordinary wheel classifies as mouse")
check(classifier.classify(isContinuous: true, hasPhase: true, hasMomentum: false, scrollCount: 0) == .trackpad, "phase metadata classifies as trackpad")
check(classifier.classify(isContinuous: true, hasPhase: false, hasMomentum: true, scrollCount: 0) == .trackpad, "momentum metadata classifies as trackpad")
check(classifier.classify(isContinuous: true, hasPhase: false, hasMomentum: false, scrollCount: 1) == .trackpad, "scroll-count metadata classifies as trackpad")
check(classifier.classify(isContinuous: true, hasPhase: false, hasMomentum: false, scrollCount: 0) == .trackpad, "ambiguous event inherits last known device")

var freshClassifier = ScrollDeviceClassifier()
check(freshClassifier.classify(isContinuous: true, hasPhase: false, hasMomentum: false, scrollCount: 0) == .unknown, "ambiguous event stays unknown without history")
print("All validation checks passed")
