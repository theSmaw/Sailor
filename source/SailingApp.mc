import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class SailingApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        scheduleTideFetch();
    }

    function onStop(state as Dictionary?) as Void {
    }

    // Repeating background fetch. 6h stays under Stormglass's free 10/day cap;
    // the fetched window covers 1.5 days so the watchface always has a "next" tide.
    function scheduleTideFetch() as Void {
        if (Toybox has :Background) {
            Background.registerForTemporalEvent(new Time.Duration(6 * 60 * 60));
        }
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [ new TideServiceDelegate() ];
    }

    function onBackgroundData(data as Application.PersistableType) as Void {
        if (data instanceof Lang.Dictionary) {
            Application.Storage.setValue("tide", data);
        }
        WatchUi.requestUpdate();
    }

    function onSettingsChanged() as Void {
        scheduleTideFetch();
        WatchUi.requestUpdate();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [ new SailingView() ];
    }
}
