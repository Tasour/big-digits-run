import Toybox.Lang;
import Toybox.Test;

(:test)
function testFieldInitialize(logger as Test.Logger) as Lang.Boolean {
    var f = new BigDigitsRunField();
    Test.assert(f != null);
    return true;
}
