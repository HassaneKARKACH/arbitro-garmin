import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

const MODE_HOME = 0;
const MODE_SETUP = 1;
const MODE_MATCH = 2;
const MODE_LIST = 3;
const MODE_END = 4;
const MODE_TUTO = 5;
const MODE_COURT = 6;

// Navigation : réglages un choix par écran, puis listes Pause / Activité / Confirmation.
// Tout est dessiné par l'écran racine ; ce module ne tient que l'état et les actions.
module Flow {

    const STEP_RESUME = 0;
    const STEP_TYPE = 1;
    const STEP_FORMAT = 2;
    const STEP_POS = 4;     // double : mon côté, gauche ou droite

    const LIST_PAUSE = 0;
    const LIST_END = 1;
    const LIST_CONFIRM = 2;

    var step as Number = 0;
    var index as Number = 0;
    var list as Number = 0;
    var focus as Number = 0;
    var confirmFrom as Number = 0;
    var myPos as Number = 0;
    var courtTeam as Number = 0;       // camp dont on demande le premier serveur
    // Pastille mise en avant aux boutons, -1 si aucune. Au début du match : camp * 2 + côté
    // (en simple : le camp). En cours de match : le joueur (0 ou 1).
    var courtPick as Number = -1;
    var courtInMatch as Boolean = false;
    var tutoPage as Number = 0;
    var tutoFromPause as Boolean = false;

    function title() as String {
        if (step == STEP_RESUME) {
            return "Match en cours";
        } else if (step == STEP_TYPE) {
            return "Tennis";
        } else if (step == STEP_FORMAT) {
            return "Format";
        }
        return "Ma position";
    }

    function options() as Array< Array<String> > {
        var d = getApp().draft;
        if (step == STEP_RESUME) {
            return [["Reprendre", "Le match continue"], ["Nouveau match", "Efface le match en cours"]] as Array< Array<String> >;
        } else if (step == STEP_TYPE) {
            return [["Simple", "1 contre 1"], ["Double", "2 contre 2"]] as Array< Array<String> >;
        } else if (step == STEP_FORMAT) {
            if (d.padel) {
                return [["Punto de oro", "Décisif à 40-40"], ["Avantages", "Deux points d'écart"], ["Star point", "Décisif à la 3e égalité"]] as Array< Array<String> >;
            }
            return [["Classique", "3e set complet"], ["Super tie-break", "3e set en 10 points"], ["Sans avantage", "Point décisif à 40-40"]] as Array< Array<String> >;
        }
        return [["Gauche", "Je joue côté gauche"], ["Droite", "Je joue côté droit"]] as Array< Array<String> >;
    }

    function openStep(s as Number) as Void {
        step = s;
        index = 0;
        getApp().mode = MODE_SETUP;
        WatchUi.requestUpdate();
    }

    function move(delta as Number) as Void {
        var n = options().size();
        index = (index + delta + n) % n;
        WatchUi.requestUpdate();
    }

    function chooseSport(padel as Boolean) as Void {
        var d = getApp().draft;
        d.padel = padel;
        d.isDouble = padel;
        openStep(padel ? STEP_FORMAT : STEP_TYPE);
    }

    function applyFormat(d as Score.Config, id as Number) as Void {
        d.setsToWin = 2;
        d.gamesPerSet = 6;
        d.tiebreak = true;
        if (d.padel) {
            d.superFinal = false;
            d.deuce = id == 0 ? Score.DEUCE_GOLDEN : (id == 1 ? Score.DEUCE_ADVANTAGE : Score.DEUCE_STAR);
        } else {
            d.superFinal = id != 0;
            d.deuce = id == 2 ? Score.DEUCE_GOLDEN : Score.DEUCE_ADVANTAGE;
        }
    }

    // « Qui sert ? » : demandé à un camp juste avant son premier jeu de service du set.
    function openCourt(team as Number, inMatch as Boolean) as Void {
        var app = getApp();
        var match = app.match;
        courtTeam = team;
        courtInMatch = inMatch;
        courtPick = 0;
        if (match != null) {
            courtPick = match.firstServer(team, match.state().setIndex()); // par défaut, comme au set précédent
        }
        app.mode = MODE_COURT;
        WatchUi.requestUpdate();
    }

    // Début du match : un seul écran avec les deux camps ; toucher le joueur qui sert le premier jeu.
    function openFirst() as Void {
        courtInMatch = false;
        courtPick = -1;
        getApp().mode = MODE_COURT;
        WatchUi.requestUpdate();
    }

    function courtMove(delta as Number) as Void {
        var n = (courtInMatch || !getApp().draft.isDouble) ? 2 : 4;
        courtPick = courtPick < 0 ? (delta > 0 ? 0 : n - 1) : (courtPick + delta + n) % n;
        WatchUi.requestUpdate();
    }

    // Premier serveur du match : son camp sert le premier jeu.
    function courtChooseFirst(team as Number, side as Number) as Void {
        var d = getApp().draft;
        d.firstTeam = team;
        var player = 0;
        if (d.isDouble) {
            player = team == 0 ? (side == myPos ? 0 : 1) : side;
        }
        startMatch(team, player);
        WatchUi.requestUpdate();
    }

    function courtChoose(player as Number) as Void {
        var app = getApp();
        var match = app.match;
        if (!courtInMatch) {
            startMatch(courtTeam, player);
        } else {
            if (match != null) {
                match.setFirstServer(courtTeam, match.state().setIndex(), player);
                app.persist();
            }
            app.mode = MODE_MATCH;
        }
        WatchUi.requestUpdate();
    }

    // En double : si le camp qui va servir n'a pas encore choisi son premier serveur du set, on le demande.
    function askServerIfNeeded() as Void {
        var match = getApp().match;
        if (match == null || !match.config.isDouble) {
            return;
        }
        var s = match.state();
        var i = s.setIndex();
        var team = match.serverTeam();
        if (s.winner == -1 && !s.inTB && s.g0[i] + s.g1[i] <= 1 && !match.hasFirstServer(team, i)) {
            openCourt(team, true);
        }
    }

    function startMatch(team as Number, player as Number) as Void {
        var app = getApp();
        var cfg = new Score.Config();
        cfg.fromArray(app.draft.toArray());
        var match = new Score.Match(cfg);
        if (cfg.isDouble) {
            match.myPos = myPos;
            match.setFirstServer(team, 0, player);
        }
        app.match = match;
        app.persist();
        if (Application.Storage.getValue("tuto") == null) {
            // premier match : les gestes de base d'abord, le chrono démarre ensuite
            openTuto(false);
        } else {
            app.recorder.start(cfg.padel);
            app.mode = MODE_MATCH;
        }
    }

    function openTuto(fromPause as Boolean) as Void {
        tutoPage = 0;
        tutoFromPause = fromPause;
        getApp().mode = MODE_TUTO;
        WatchUi.requestUpdate();
    }

    function tutoMove(delta as Number) as Void {
        if (tutoPage + delta > 1) {
            closeTuto();
        } else if (tutoPage + delta >= 0) {
            tutoPage += delta;
            WatchUi.requestUpdate();
        }
    }

    function closeTuto() as Void {
        var app = getApp();
        if (tutoFromPause) {
            openList(LIST_PAUSE);
            return;
        }
        Application.Storage.setValue("tuto", true);
        var match = app.match;
        if (match != null) {
            app.recorder.start(match.config.padel);
        }
        app.mode = MODE_MATCH;
        WatchUi.requestUpdate();
    }

    function select() as Void {
        var app = getApp();
        var d = app.draft;
        var match = app.match;
        var id = index;
        if (step == STEP_RESUME) {
            if (id == 0 && match != null) {
                app.recorder.start(match.config.padel);
                app.mode = MODE_MATCH;
                askServerIfNeeded(); // la question était peut-être en attente quand l'app a été fermée
            } else {
                app.clearMatch();
                app.mode = MODE_HOME;
            }
        } else if (step == STEP_TYPE) {
            d.isDouble = id == 1;
            openStep(STEP_FORMAT);
        } else if (step == STEP_FORMAT) {
            applyFormat(d, id);
            if (d.isDouble) {
                openStep(STEP_POS);
            } else {
                openFirst();
            }
        } else {
            myPos = id;
            openFirst();
        }
        WatchUi.requestUpdate();
    }

    // Retour pendant les réglages. Renvoie false quand il faut quitter l'app.
    function back() as Boolean {
        var app = getApp();
        if (step == STEP_RESUME) {
            return false;
        } else if (step == STEP_TYPE) {
            app.mode = MODE_HOME;
        } else if (step == STEP_FORMAT) {
            if (app.draft.padel) {
                app.mode = MODE_HOME;
            } else {
                openStep(STEP_TYPE);
            }
        } else {
            openStep(STEP_FORMAT);
        }
        WatchUi.requestUpdate();
        return true;
    }

    function listTitle() as String {
        if (list == LIST_PAUSE) {
            return "PAUSE";
        } else if (list == LIST_END) {
            return "ACTIVITÉ";
        }
        return "Supprimer ?";
    }

    function listItems() as Array<String> {
        var match = getApp().match;
        if (list == LIST_PAUSE) {
            return ["Reprendre", "Terminer", "Supprimer", "Aide"] as Array<String>;
        } else if (list == LIST_END) {
            var done = match != null && match.state().winner != -1;
            return [done ? "Annuler le point" : "Reprendre", "Supprimer"] as Array<String>;
        }
        return ["Supprimer", "Garder"] as Array<String>;
    }

    function openList(kind as Number) as Void {
        list = kind;
        focus = kind == LIST_CONFIRM ? 1 : 0; // par défaut, on garde
        getApp().mode = MODE_LIST;
        WatchUi.requestUpdate();
    }

    function moveFocus(delta as Number) as Void {
        var n = listItems().size();
        focus = (focus + delta + n) % n;
        WatchUi.requestUpdate();
    }

    function listSelect(i as Number) as Void {
        var app = getApp();
        var match = app.match;
        if (list == LIST_PAUSE) {
            if (i == 0) {
                app.recorder.resume();
                app.mode = MODE_MATCH;
            } else if (i == 1) {
                app.mode = MODE_END; // l'activité reste en pause
            } else if (i == 3) {
                openTuto(true);
                return;
            } else {
                confirmFrom = LIST_PAUSE;
                openList(LIST_CONFIRM);
            }
        } else if (list == LIST_END) {
            if (i == 0) {
                if (match != null && match.state().winner != -1) {
                    match.undo();
                    app.persist();
                }
                app.recorder.resume();
                app.mode = MODE_MATCH;
            } else {
                confirmFrom = LIST_END;
                openList(LIST_CONFIRM);
            }
        } else if (i == 0) {
            app.recorder.discard();
            app.clearMatch();
            app.mode = MODE_HOME;
        } else {
            listBack();
        }
        WatchUi.requestUpdate();
    }

    function listBack() as Void {
        var app = getApp();
        if (list == LIST_PAUSE) {
            app.recorder.resume();
            app.mode = MODE_MATCH;
        } else if (list == LIST_END) {
            app.mode = MODE_END;
        } else if (confirmFrom == LIST_PAUSE) {
            openList(LIST_PAUSE);
        } else {
            app.mode = MODE_END;
        }
        WatchUi.requestUpdate();
    }

    function saveActivity() as Void {
        var app = getApp();
        var match = app.match;
        if (match != null) {
            app.recorder.save(match);
        }
        app.clearMatch();
        app.mode = MODE_HOME;
        WatchUi.requestUpdate();
    }
}
