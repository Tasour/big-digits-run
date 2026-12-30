import Toybox.Graphics;
import Toybox.Lang;

// Seven-segment digits in the Big Digits style, shared by the run field.
module SegDraw {
    function digit(dc as Graphics.Dc, x as Number, y as Number, d as Number,
            w as Number, h as Number, s as Number, mid as Number) as Void {
        if (d == 1) {
            dc.fillRectangle(x + (w - s) / 2, y, s, h);
            return;
        }
        var low = h - s;
        var a = (d == 0 || d == 2 || d == 3 || d == 5 || d == 6 || d == 7 || d == 8 || d == 9);
        var b = (d == 0 || d == 2 || d == 3 || d == 4 || d == 7 || d == 8 || d == 9);
        var c = (d == 0 || d == 3 || d == 4 || d == 5 || d == 6 || d == 7 || d == 8 || d == 9);
        var dd = (d == 0 || d == 2 || d == 3 || d == 5 || d == 6 || d == 8 || d == 9);
        var e = (d == 0 || d == 2 || d == 6 || d == 8);
        var f = (d == 0 || d == 4 || d == 5 || d == 6 || d == 8 || d == 9);
        var g = (d == 2 || d == 3 || d == 4 || d == 5 || d == 6 || d == 8 || d == 9);
        if (a) { dc.fillRectangle(x, y, w, s); }
        if (g) { dc.fillRectangle(x, y + mid, w, s); }
        if (dd) { dc.fillRectangle(x, y + low, w, s); }
        if (f) { dc.fillRectangle(x, y, s, mid + s); }
        if (b) { dc.fillRectangle(x + w - s, y, s, mid + s); }
        if (e) { dc.fillRectangle(x, y + mid, s, h - mid); }
        if (c) { dc.fillRectangle(x + w - s, y + mid, s, h - mid); }
    }

    function textWidth(text as String, dw as Number, colonW as Number, gap as Number) as Number {
        var total = 0;
        var tokens = 0;
        for (var i = 0; i < text.length(); i++) {
            var ch = text.substring(i, i + 1);
            if (ch.equals(":")) {
                total += colonW;
                tokens++;
            } else if (!ch.equals(" ") && !ch.equals("-")) {
                total += dw;
                tokens++;
            }
        }
        if (tokens > 1) {
            total += gap * (tokens - 1);
        }
        return total;
    }

    // Draw text containing digits and ':' (e.g. 4:30, --:--) centred on cx, cy.
    function pace(dc as Graphics.Dc, text as String, cx as Number, cy as Number,
            dw as Number, dh as Number, s as Number, colonW as Number, gap as Number) as Void {
        var total = textWidth(text, dw, colonW, gap);
        var x = cx - total / 2;
        var y = cy - dh / 2;
        var mid = (dh - s) / 2;
        var dotH = s + 1;
        for (var i = 0; i < text.length(); i++) {
            var ch = text.substring(i, i + 1);
            var w = 0;
            if (ch.equals(":")) {
                dc.fillRectangle(x, y + dh / 4 - dotH / 2, colonW, dotH);
                dc.fillRectangle(x, y + (3 * dh) / 4 - dotH / 2, colonW, dotH);
                w = colonW;
            } else if (ch.equals("-")) {
                dc.fillRectangle(x, y + dh / 2 - s / 2, dw, s);
                w = dw;
            } else {
                var d = ch.toNumber();
                if (d != null) {
                    digit(dc, x, y, d as Number, dw, dh, s, mid);
                }
                w = dw;
            }
            x += w + gap;
        }
    }
}
