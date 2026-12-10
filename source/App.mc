import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ArbitroApp extends Application.AppBase {

    var match as Score.Match or Null = null;
    var draft as Score.Config = new Score.Config();
    var recorder as Recorder = new Recorder();
    var mode as Number = MODE_HOME; // ce que montre l'écran racine

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        // Un match laissé en cours est repris tel quel.
        var saved = Application.Storage.getValue("match");
        if (saved instanceof Dictionary) {
            match = Score.fromStorage(saved as Dictionary);
            if (match != null) {
                mode = MODE_SETUP;
                Flow.step = Flow.STEP_RESUME;
                Flow.index = 0;
            }
        }
    }

    function onStop(state as Dictionary?) as Void {
        // Si l'app est fermée en plein match, l'activité est enregistrée plutôt que perdue.
        var m = match;
        if (m != null && recorder.isActive()) {
            recorder.save(m);
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new RootView(), new RootDelegate()];
    }

    function persist() as Void {
        var m = match;
        if (m == null) {
            Application.Storage.deleteValue("match");
        } else {
            Application.Storage.setValue("match", m.toStorage());
        }
    }

    function clearMatch() as Void {
        match = null;
        persist();
    }
}

function getApp() as ArbitroApp {
    return Application.getApp() as ArbitroApp;
}
