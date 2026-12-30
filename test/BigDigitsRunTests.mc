import Toybox.Lang;
import Toybox.Test;

(:debug)
function near(a as Float, b as Float, tol as Float) as Boolean {
    return (a - b).abs() <= tol;
}

(:test)
function testPaceFormat(logger as Test.Logger) as Boolean {
    Test.assert(RunFormat.formatPace(270).equals("4:30"));
    Test.assert(RunFormat.formatPace(300).equals("5:00"));
    Test.assert(RunFormat.formatPace(600).equals("10:00"));
    Test.assert(RunFormat.formatPace(59).equals("0:59"));
    Test.assert(RunFormat.formatPace(null).equals("--:--"));
    return true;
}

(:test)
function testPaceSeconds(logger as Test.Logger) as Boolean {
    // 3.333 m/s = 5:00 /km
    var p = RunFormat.paceSeconds(3.3333, true);
    Test.assert(p != null && (p as Number) == 300);
    // 3.333 m/s = 8:03 /mi
    var m = RunFormat.paceSeconds(3.3333, false);
    Test.assert(m != null && (m as Number) == 483);
    Test.assert(RunFormat.paceSeconds(0.0, true) == null);
    Test.assert(RunFormat.paceSeconds(0.2, true) == null);
    Test.assert(RunFormat.paceSeconds(0.4, true) != null);
    return true;
}

(:test)
function testClockAndDistance(logger as Test.Logger) as Boolean {
    Test.assert(RunFormat.formatClock(0).equals("0:00"));
    Test.assert(RunFormat.formatClock(65000).equals("1:05"));
    Test.assert(RunFormat.formatClock(3661000).equals("1:01:01"));
    Test.assert(RunFormat.formatClock(-5).equals("0:00"));
    Test.assert(RunFormat.formatDistance(1000.0, true).equals("1.00"));
    Test.assert(RunFormat.formatDistance(1609.344, false).equals("1.00"));
    Test.assert(RunFormat.formatDistance(-10.0, true).equals("0.00"));
    Test.assert(RunFormat.formatInt(null).equals("--"));
    Test.assert(RunFormat.formatInt(142).equals("142"));
    return true;
}

(:test)
function testPaceSmoother(logger as Test.Logger) as Boolean {
    var s = new PaceSmoother(5);
    var a = s.update(3.0, 1000);
    Test.assert(a != null && near(a as Float, 3.0, 0.001));
    // 5 s window, 1 s step: 20% towards the new speed
    var b = s.update(5.0, 2000);
    Test.assert(b != null && near(b as Float, 3.4, 0.001));
    var c = s.update(5.0, 3000);
    Test.assert(c != null && near(c as Float, 3.72, 0.001));
    // a gap larger than 2 windows restarts from the new sample
    var d = s.update(2.0, 20000);
    Test.assert(d != null && near(d as Float, 2.0, 0.001));
    // null or non-positive speed resets
    Test.assert(s.update(null, 21000) == null);
    var e = s.update(4.0, 22000);
    Test.assert(e != null && near(e as Float, 4.0, 0.001));
    s.reset();
    Test.assert(s.current() == 0.0);
    return true;
}
