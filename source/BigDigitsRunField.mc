import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Big Digits Run — single full-screen running data field.
// Layout: timer + distance on top, huge smoothed pace in the middle (5 s window),
// heart rate + cadence at the bottom. No network, no background, no extra permission.
class BigDigitsRunField extends WatchUi.DataField {
    const SMOOTH_WINDOW_SEC = 5;

    hidden var _smoother as PaceSmoother;
    hidden var _paceSec as Number?;
    hidden var _timerMs as Number = 0;
    hidden var _distanceM as Float = 0.0;
    hidden var _hr as Number?;
    hidden var _cad as Number?;
    hidden var _paceMetric as Boolean = true;
    hidden var _distMetric as Boolean = true;

    hidden var _timeLabel as String;
    hidden var _distLabel as String;
    hidden var _hrLabel as String;
    hidden var _cadLabel as String;

    function initialize() {
        DataField.initialize();
        _smoother = new PaceSmoother(SMOOTH_WINDOW_SEC);
        _timeLabel = WatchUi.loadResource(Rez.Strings.TimeLabel) as String;
        _distLabel = WatchUi.loadResource(Rez.Strings.DistLabel) as String;
        _hrLabel = WatchUi.loadResource(Rez.Strings.HrLabel) as String;
        _cadLabel = WatchUi.loadResource(Rez.Strings.CadLabel) as String;
    }

    function compute(info as Activity.Info) as Void {
        var settings = System.getDeviceSettings();
        _paceMetric = settings.paceUnits == System.UNIT_METRIC;
        _distMetric = settings.distanceUnits == System.UNIT_METRIC;

        var timer = info.timerTime;
        _timerMs = timer != null ? timer as Number : 0;
        var dist = info.elapsedDistance;
        _distanceM = dist != null ? dist as Float : 0.0;

        if (info.timerState == Activity.TIMER_STATE_ON) {
            var speed = info.currentSpeed;
            var smoothed = _smoother.update(speed != null ? speed as Float : null,
                timer != null ? timer as Number : null);
            _paceSec = smoothed != null ? RunFormat.paceSeconds(smoothed as Float, _paceMetric) : null;
        } else if (timer == null || (timer as Number) == 0) {
            _smoother.reset();
            _paceSec = null;
        }

        var hr = info.currentHeartRate;
        _hr = hr != null ? hr as Number : null;
        var cad = info.currentCadence;
        _cad = cad != null ? cad as Number : null;
    }

    function onTimerReset() as Void {
        _smoother.reset();
        _paceSec = null;
        _timerMs = 0;
        _distanceM = 0.0;
        _hr = null;
        _cad = null;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var bg = getBackgroundColor();
        var fg = bg == Graphics.COLOR_BLACK ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
        var grey = bg == Graphics.COLOR_BLACK ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_DK_GRAY;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(fg, bg);
        dc.clear();

        // Top row: timer (left) and distance (right)
        dc.setColor(grey, Graphics.COLOR_TRANSPARENT);
        dc.drawText(78, 30, Graphics.FONT_XTINY, _timeLabel, center);
        dc.drawText(182, 30, Graphics.FONT_XTINY, _distLabel + " " + RunFormat.distanceUnit(_distMetric), center);
        dc.setColor(fg, Graphics.COLOR_TRANSPARENT);
        dc.drawText(78, 48, Graphics.FONT_SMALL, RunFormat.formatClock(_timerMs), center);
        dc.drawText(182, 48, Graphics.FONT_SMALL, RunFormat.formatDistance(_distanceM, _distMetric), center);

        // Main: smoothed pace in 7-segment digits
        var paceText = RunFormat.formatPace(_paceSec);
        dc.setColor(_paceSec == null ? grey : fg, Graphics.COLOR_TRANSPARENT);
        SegDraw.pace(dc, paceText, 130, 122, 36, 62, 9, 8, 5);
        dc.setColor(grey, Graphics.COLOR_TRANSPARENT);
        dc.drawText(130, 172, Graphics.FONT_TINY, RunFormat.paceUnit(_paceMetric), center);

        // Bottom row: heart rate (left) and cadence (right)
        dc.setColor(grey, Graphics.COLOR_TRANSPARENT);
        dc.drawText(78, 200, Graphics.FONT_XTINY, _hrLabel, center);
        dc.drawText(182, 200, Graphics.FONT_XTINY, _cadLabel, center);
        dc.setColor(fg, Graphics.COLOR_TRANSPARENT);
        dc.drawText(78, 220, Graphics.FONT_SMALL, RunFormat.formatInt(_hr), center);
        dc.drawText(182, 220, Graphics.FONT_SMALL, RunFormat.formatInt(_cad), center);
    }
}
