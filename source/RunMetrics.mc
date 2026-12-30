import Toybox.Lang;

// Formatting and pure calculations for the Big Digits Run data field.
module RunFormat {
    // Seconds per unit (km or mile) from speed in m/s, or null when not moving / absurdly slow.
    function paceSeconds(speed as Float, metric as Boolean) as Number? {
        if (speed <= 0.3) {
            return null;
        }
        var unit = metric ? 1000.0 : 1609.344;
        var sec = unit / speed;
        if (sec > 3599.0) {
            return null;
        }
        return (sec + 0.5).toNumber();
    }

    function formatPace(sec as Number?) as String {
        if (sec == null) {
            return "--:--";
        }
        var s = sec as Number;
        if (s < 0) {
            s = 0;
        }
        return (s / 60).format("%d") + ":" + (s % 60).format("%02d");
    }

    function formatClock(ms as Number) as String {
        var secs = ms / 1000;
        if (secs < 0) {
            secs = 0;
        }
        var h = secs / 3600;
        var m = (secs % 3600) / 60;
        var s = secs % 60;
        if (h > 0) {
            return h.format("%d") + ":" + m.format("%02d") + ":" + s.format("%02d");
        }
        return m.format("%d") + ":" + s.format("%02d");
    }

    function formatDistance(meters as Float, metric as Boolean) as String {
        var d = meters < 0.0 ? 0.0 : meters;
        var unit = metric ? 1000.0 : 1609.344;
        return (d / unit).format("%.2f");
    }

    function distanceUnit(metric as Boolean) as String {
        return metric ? "km" : "mi";
    }

    function paceUnit(metric as Boolean) as String {
        return metric ? "/km" : "/mi";
    }

    function formatInt(v as Number?) as String {
        return v == null ? "--" : (v as Number).format("%d");
    }
}

// Time-weighted exponential smoothing of speed over a window in seconds.
class PaceSmoother {
    hidden var _windowMs as Number;
    hidden var _speed as Float = 0.0;
    hidden var _lastTimer as Number?;

    function initialize(windowSec as Number) {
        _windowMs = windowSec * 1000;
    }

    function reset() as Void {
        _speed = 0.0;
        _lastTimer = null;
    }

    function update(speed as Float?, timerMs as Number?) as Float? {
        if (speed == null || timerMs == null) {
            reset();
            return null;
        }
        var sp = speed as Float;
        var tm = timerMs as Number;
        if (sp <= 0.0) {
            reset();
            return null;
        }
        var last = _lastTimer;
        if (last == null || tm <= (last as Number) || tm - (last as Number) > _windowMs * 2) {
            _speed = sp;
            _lastTimer = tm;
            return _speed;
        }
        var dt = (tm - (last as Number)).toFloat();
        _lastTimer = tm;
        var alpha = dt / _windowMs.toFloat();
        if (alpha > 1.0) {
            alpha = 1.0;
        }
        if (alpha < 0.0) {
            alpha = 0.0;
        }
        _speed += (sp - _speed) * alpha;
        return _speed;
    }

    function current() as Float {
        return _speed;
    }
}
