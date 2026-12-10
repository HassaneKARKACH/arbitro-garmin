import Toybox.Application;
import Toybox.Lang;

// Moteur de score : logique pure, sans affichage.
// Un match = une configuration + la suite des points (0 = nous, 1 = eux).
// Le score est toujours recalculé depuis cette suite : annuler = retirer le dernier point.
module Score {

    const DEUCE_ADVANTAGE = 0; // avantages
    const DEUCE_GOLDEN = 1;    // point décisif / punto de oro
    const DEUCE_STAR = 2;      // avantages aux deux premières égalités, décisif à la troisième

    const EV_NONE = 0;
    const EV_POINT = 1;
    const EV_GAME = 2;
    const EV_SET = 3;
    const EV_MATCH = 4;

    const STAKE_NONE = 0;
    const STAKE_BREAK = 1;
    const STAKE_SET = 2;
    const STAKE_MATCH = 3;

    const TB_POINTS = 7;
    const SUPER_TB_POINTS = 10;

    class Config {
        var padel as Boolean = false;
        var isDouble as Boolean = false;
        var setsToWin as Number = 2;
        var gamesPerSet as Number = 6;
        var deuce as Number = DEUCE_ADVANTAGE;
        var tiebreak as Boolean = true;
        var superFinal as Boolean = false; // super tie-break au set décisif
        var firstTeam as Number = 0;       // équipe qui sert le premier jeu

        function initialize() {
        }

        function toArray() as Array<Number> {
            return [padel ? 1 : 0, isDouble ? 1 : 0, setsToWin, gamesPerSet, deuce,
                    tiebreak ? 1 : 0, superFinal ? 1 : 0, firstTeam] as Array<Number>;
        }

        function fromArray(a as Array<Number>) as Void {
            padel = a[0] == 1;
            isDouble = a[1] == 1;
            setsToWin = a[2];
            gamesPerSet = a[3];
            deuce = a[4];
            tiebreak = a[5] == 1;
            superFinal = a[6] == 1;
            firstTeam = a[7];
        }
    }

    // État du match après une suite de points.
    class State {
        var g0 as Array<Number> = [0] as Array<Number>;   // jeux de chaque set, nous
        var g1 as Array<Number> = [0] as Array<Number>;   // jeux de chaque set, eux
        var tb0 as Array<Number> = [-1] as Array<Number>; // points du tie-break, -1 s'il n'y en a pas eu
        var tb1 as Array<Number> = [-1] as Array<Number>;
        var sup as Array<Boolean> = [false] as Array<Boolean>; // set joué en super tie-break
        var setsWon as Array<Number> = [0, 0] as Array<Number>;
        var pts as Array<Number> = [0, 0] as Array<Number>;
        var gamesPlayed as Number = 0; // compteur de rotation du service
        var inTB as Boolean = false;
        var tbTarget as Number = TB_POINTS;
        var winner as Number = -1;
        var changeEnds as Boolean = false;
        var event as Number = EV_NONE;
        var eventTeam as Number = -1;

        function initialize() {
        }

        function copy() as State {
            var c = new State();
            c.g0 = g0.slice(0, null);
            c.g1 = g1.slice(0, null);
            c.tb0 = tb0.slice(0, null);
            c.tb1 = tb1.slice(0, null);
            c.sup = sup.slice(0, null);
            c.setsWon = setsWon.slice(0, null);
            c.pts = pts.slice(0, null);
            c.gamesPlayed = gamesPlayed;
            c.inTB = inTB;
            c.tbTarget = tbTarget;
            c.winner = winner;
            c.changeEnds = changeEnds;
            c.event = event;
            c.eventTeam = eventTeam;
            return c;
        }

        function setIndex() as Number {
            return g0.size() - 1;
        }

        function games(t as Number) as Number {
            return (t == 0 ? g0 : g1)[setIndex()];
        }

        function isSuper() as Boolean {
            return inTB && sup[setIndex()];
        }

        function addGame(t as Number) as Void {
            var i = setIndex();
            if (t == 0) {
                g0[i] = g0[i] + 1;
            } else {
                g1[i] = g1[i] + 1;
            }
        }
    }

    function closeSet(s as State, t as Number, cfg as Config) as Void {
        var i = s.setIndex();
        s.setsWon[t] = s.setsWon[t] + 1;
        s.event = EV_SET;
        s.inTB = false;
        if (s.setsWon[t] == cfg.setsToWin) {
            s.winner = t;
            s.event = EV_MATCH;
            s.changeEnds = false;
            return;
        }
        s.changeEnds = (s.g0[i] + s.g1[i]) % 2 == 1;
        var decider = s.setsWon[0] == cfg.setsToWin - 1 && s.setsWon[1] == cfg.setsToWin - 1;
        var isSuper = decider && cfg.superFinal;
        s.g0.add(0);
        s.g1.add(0);
        s.tb0.add(-1);
        s.tb1.add(-1);
        s.sup.add(isSuper);
        s.inTB = isSuper;
        s.tbTarget = isSuper ? SUPER_TB_POINTS : TB_POINTS;
    }

    function apply(s as State, t as Number, cfg as Config) as Void {
        if (s.winner != -1) {
            return;
        }
        var o = 1 - t;
        var i = s.setIndex();
        s.changeEnds = false;
        s.event = EV_POINT;
        s.eventTeam = t;
        s.pts[t] = s.pts[t] + 1;

        if (s.inTB) {
            if (s.pts[t] >= s.tbTarget && s.pts[t] - s.pts[o] >= 2) {
                s.addGame(t);
                s.tb0[i] = s.pts[0];
                s.tb1[i] = s.pts[1];
                s.pts = [0, 0] as Array<Number>;
                s.gamesPlayed = s.gamesPlayed + 1;
                closeSet(s, t, cfg);
            } else if ((s.pts[0] + s.pts[1]) % 6 == 0) {
                s.changeEnds = true;
            }
            return;
        }

        var lead = s.pts[t] - s.pts[o];
        var decided = cfg.deuce == DEUCE_GOLDEN || (cfg.deuce == DEUCE_STAR && s.pts[t] == 6);
        if (!(s.pts[t] >= 4 && (lead >= 2 || decided))) {
            return;
        }
        s.addGame(t);
        s.pts = [0, 0] as Array<Number>;
        s.gamesPlayed = s.gamesPlayed + 1;
        s.event = EV_GAME;
        var mine = s.games(t);
        var theirs = s.games(o);
        if (mine >= cfg.gamesPerSet && mine - theirs >= 2) {
            closeSet(s, t, cfg);
            return;
        }
        s.changeEnds = (mine + theirs) % 2 == 1;
        if (cfg.tiebreak && mine == cfg.gamesPerSet && theirs == cfg.gamesPerSet) {
            s.inTB = true;
            s.tbTarget = TB_POINTS;
        }
    }

    class Match {
        var config as Config;
        var points as Array<Number> = [] as Array<Number>;
        // En double : qui sert en premier chez nous à chaque set (0 = moi, 1 = partenaire).
        var setup as Array<Number> = [] as Array<Number>;
        // Idem chez les adversaires (0 = joueur de gauche, 1 = joueur de droite).
        var setupThem as Array<Number> = [] as Array<Number>;
        // Mon côté en double : 0 = gauche, 1 = droite.
        var myPos as Number = 0;
        private var _state as State or Null = null;

        function initialize(cfg as Config) {
            config = cfg;
        }

        function state() as State {
            var s = _state;
            if (s == null) {
                s = new State();
                for (var i = 0; i < points.size() && s.winner == -1; i++) {
                    apply(s, points[i], config);
                }
                _state = s;
            }
            return s;
        }

        function addPoint(t as Number) as Void {
            if (state().winner != -1) {
                return;
            }
            points.add(t);
            _state = null;
        }

        function undo() as Boolean {
            if (points.size() == 0) {
                return false;
            }
            points = points.slice(0, points.size() - 1);
            _state = null;
            return true;
        }

        // Premier serveur de notre équipe pour un set : un set sans choix reprend le précédent.
        function ourFirstServer(setIdx as Number) as Number {
            var v = 0;
            for (var i = 0; i <= setIdx && i < setup.size(); i++) {
                if (setup[i] == 0 || setup[i] == 1) {
                    v = setup[i];
                }
            }
            return v;
        }

        function setOurFirstServer(setIdx as Number, player as Number) as Void {
            while (setup.size() <= setIdx) {
                setup.add(-1);
            }
            setup[setIdx] = player;
        }

        // Premier serveur d'une équipe pour un set (équipe 0 = nous, 1 = adversaires).
        function firstServer(team as Number, setIdx as Number) as Number {
            var a = team == 0 ? setup : setupThem;
            var v = 0;
            for (var i = 0; i <= setIdx && i < a.size(); i++) {
                if (a[i] == 0 || a[i] == 1) {
                    v = a[i];
                }
            }
            return v;
        }

        // Vrai si ce camp a déjà choisi son premier serveur pour ce set.
        function hasFirstServer(team as Number, setIdx as Number) as Boolean {
            var a = team == 0 ? setup : setupThem;
            return setIdx < a.size() && (a[setIdx] == 0 || a[setIdx] == 1);
        }

        function setFirstServer(team as Number, setIdx as Number, player as Number) as Void {
            var a = team == 0 ? setup : setupThem;
            while (a.size() <= setIdx) {
                a.add(-1);
            }
            a[setIdx] = player;
        }

        // Joueur qui sert (ou servira) dans une équipe : les deux alternent dans le set.
        function teamServer(team as Number) as Number {
            var s = state();
            var shift = s.inTB ? (s.pts[0] + s.pts[1] + 1) / 2 : 0;
            var i = s.setIndex();
            var turn = (s.g0[i] + s.g1[i] + shift) / 2;
            var first = firstServer(team, i);
            return turn % 2 == 0 ? first : 1 - first;
        }

        // Les équipes alternent sur tout le match (un tie-break compte pour un jeu).
        function serverTeamOf(s as State) as Number {
            var shift = s.inTB ? (s.pts[0] + s.pts[1] + 1) / 2 : 0;
            return (config.firstTeam + s.gamesPlayed + shift) % 2;
        }

        function serverTeam() as Number {
            return serverTeamOf(state());
        }

        // Chez nous, en double : 0 = moi, 1 = partenaire. Les deux alternent dans le set.
        function ourServer() as Number {
            var s = state();
            var shift = s.inTB ? (s.pts[0] + s.pts[1] + 1) / 2 : 0;
            var i = s.setIndex();
            var turn = (s.g0[i] + s.g1[i] + shift) / 2;
            var first = ourFirstServer(i);
            return turn % 2 == 0 ? first : 1 - first;
        }

        // Droite sur les points pairs du jeu, gauche sur les impairs.
        function serveFromRight() as Boolean {
            var s = state();
            return (s.pts[0] + s.pts[1]) % 2 == 0;
        }

        function isDeuce() as Boolean {
            var s = state();
            return !s.inTB && s.pts[0] >= 3 && s.pts[0] == s.pts[1];
        }

        // Point décisif, punto de oro ou star point.
        function isDecisive() as Boolean {
            var s = state();
            return isDeuce() && (config.deuce == DEUCE_GOLDEN || (config.deuce == DEUCE_STAR && s.pts[0] == 5));
        }

        function label(t as Number) as String {
            var s = state();
            var a = s.pts[t];
            var b = s.pts[1 - t];
            if (s.inTB) {
                return a.toString();
            }
            if (a >= 3 && b >= 3) {
                return a > b ? "AV" : "40";
            }
            return ["0", "15", "30", "40"][a];
        }

        // Enjeu le plus fort du prochain point : on simule le point pour chaque équipe.
        // Résultat : [enjeu, équipe].
        function stake() as Array<Number> {
            var s = state();
            var best = [STAKE_NONE, -1] as Array<Number>;
            if (s.winner != -1) {
                return best;
            }
            var serving = serverTeamOf(s);
            for (var t = 0; t < 2; t++) {
                var c = s.copy();
                apply(c, t, config);
                var kind = STAKE_NONE;
                if (c.winner != -1) {
                    kind = STAKE_MATCH;
                } else if (c.setsWon[t] > s.setsWon[t]) {
                    kind = STAKE_SET;
                } else if (!s.inTB && c.event == EV_GAME && serving != t) {
                    kind = STAKE_BREAK;
                }
                if (kind > best[0]) {
                    best = [kind, t] as Array<Number>;
                }
            }
            return best;
        }

        // "6-4 6-7(5) 10-7", notre score en premier. Avec skipCurrent, le set en cours est omis.
        function scoreText(skipCurrent as Boolean) as String {
            var s = state();
            var out = "";
            var n = s.g0.size() - (skipCurrent ? 1 : 0);
            for (var i = 0; i < n; i++) {
                if (s.g0[i] + s.g1[i] == 0) {
                    continue;
                }
                var part;
                if (s.sup[i] && s.tb0[i] >= 0) {
                    part = s.tb0[i].toString() + "-" + s.tb1[i].toString();
                } else {
                    part = s.g0[i].toString() + "-" + s.g1[i].toString();
                    if (s.tb0[i] >= 0) {
                        var low = s.tb0[i] < s.tb1[i] ? s.tb0[i] : s.tb1[i];
                        part = part + "(" + low.toString() + ")";
                    }
                }
                out = out.length() == 0 ? part : out + " " + part;
            }
            return out;
        }

        function toStorage() as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType> {
            return { "c" => config.toArray(), "p" => points, "s" => setup, "t" => setupThem, "m" => myPos } as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>;
        }
    }

    function fromStorage(d as Dictionary) as Match or Null {
        var c = d["c"];
        var p = d["p"];
        var s = d["s"];
        if (!(c instanceof Array) || !(p instanceof Array) || !(s instanceof Array) || c.size() < 8) {
            return null;
        }
        var cfg = new Config();
        cfg.fromArray(c as Array<Number>);
        var m = new Match(cfg);
        m.points = p as Array<Number>;
        m.setup = s as Array<Number>;
        var t = d["t"];
        if (t instanceof Array) {
            m.setupThem = t as Array<Number>;
        }
        var pos = d["m"];
        if (pos instanceof Number) {
            m.myPos = pos;
        }
        return m;
    }
}
