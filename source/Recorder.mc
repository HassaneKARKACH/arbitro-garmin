import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.FitContributor;
import Toybox.Lang;

// Enregistre le match comme une activité Garmin (durée, fréquence cardiaque),
// avec le score final ajouté au résumé de l'activité.
class Recorder {

    private var _session as ActivityRecording.Session or Null = null;
    private var _score as FitContributor.Field or Null = null;
    private var _setsUs as FitContributor.Field or Null = null;
    private var _setsThem as FitContributor.Field or Null = null;

    function initialize() {
    }

    function isActive() as Boolean {
        return _session != null;
    }

    function start(padel as Boolean) as Void {
        if (_session != null) {
            return;
        }
        var s;
        if (padel) {
            s = ActivityRecording.createSession({ :name => "Padel", :sport => Activity.SPORT_RACKET, :subSport => Activity.SUB_SPORT_PADEL });
        } else {
            s = ActivityRecording.createSession({ :name => "Tennis", :sport => Activity.SPORT_TENNIS });
        }
        _score = s.createField("score", 0, FitContributor.DATA_TYPE_STRING, { :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 32 });
        _setsUs = s.createField("sets_won", 1, FitContributor.DATA_TYPE_UINT8, { :mesgType => FitContributor.MESG_TYPE_SESSION });
        _setsThem = s.createField("sets_lost", 2, FitContributor.DATA_TYPE_UINT8, { :mesgType => FitContributor.MESG_TYPE_SESSION });
        s.start();
        _session = s;
    }

    function pause() as Void {
        var s = _session;
        if (s != null && s.isRecording()) {
            s.stop();
        }
    }

    function resume() as Void {
        var s = _session;
        if (s != null && !s.isRecording()) {
            s.start();
        }
    }

    function save(match as Score.Match) as Void {
        var s = _session;
        if (s == null) {
            return;
        }
        var st = match.state();
        var score = _score;
        var us = _setsUs;
        var them = _setsThem;
        if (score != null && us != null && them != null) {
            var text = match.scoreText(false);
            score.setData(text.length() == 0 ? "0-0" : text);
            us.setData(st.setsWon[0]);
            them.setData(st.setsWon[1]);
        }
        if (s.isRecording()) {
            s.stop();
        }
        s.save();
        _session = null;
    }

    function discard() as Void {
        var s = _session;
        if (s != null) {
            if (s.isRecording()) {
                s.stop();
            }
            s.discard();
            _session = null;
        }
    }

    // Durée du match en secondes, d'après le chrono de l'activité.
    function elapsedSeconds() as Number {
        var info = Activity.getActivityInfo();
        if (info != null) {
            var t = info.timerTime;
            if (t != null) {
                return t / 1000;
            }
        }
        return 0;
    }

    function heartRate() as Number or Null {
        var info = Activity.getActivityInfo();
        return info != null ? info.currentHeartRate : null;
    }
}

function formatDuration(seconds as Number) as String {
    return (seconds / 3600).format("%d") + ":" + ((seconds / 60) % 60).format("%02d") + ":" + (seconds % 60).format("%02d");
}
