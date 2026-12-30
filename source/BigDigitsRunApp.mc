import Toybox.Application;
import Toybox.WatchUi;

class BigDigitsRunApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new BigDigitsRunField()];
    }
}
