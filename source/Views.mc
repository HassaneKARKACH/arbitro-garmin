import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Palette « Gazon » : noir, vert, blanc ; le violet est réservé aux moments clés.
const C_TEXT = 0xFFFFFF;
const C_MUTED = 0xB4BBB6;
const C_DARK = 0x1D2320;
const C_DOT = 0x4A4F58;
const C_ACCENT = 0x7FDCA0;
const C_FILL = 0x1F7A43;
const C_FILL2 = 0x143222;
const C_KEY = 0x6F45B8;
const C_KEYTEXT = 0xB79BEA;

const ICON_NONE = 0;
const ICON_PLAY = 1;
const ICON_FLAG = 2;
const ICON_TRASH = 3;
const ICON_CHECK = 4;
const ICON_UP = 7;
const ICON_DOWN = 8;
const ICON_TROPHY = 9;
const ICON_HELP = 10;

// Pastilles de l'écran « Qui sert ? » (grille de 416).
const COURT_Y = 222;
const COURT_R = 50;

function buzz(strong as Boolean) as Void {
    if (Attention has :vibrate) {
        if (strong) {
            Attention.vibrate([new Attention.VibeProfile(80, 120), new Attention.VibeProfile(0, 80), new Attention.VibeProfile(80, 120)] as Array<Attention.VibeProfile>);
        } else {
            Attention.vibrate([new Attention.VibeProfile(60, 60)] as Array<Attention.VibeProfile>);
        }
    }
}

// Écran racine unique : accueil, réglages, match, listes ou fin selon le mode de l'app.
// Toutes les positions sont données sur une grille de 416 points puis mises à l'échelle de la montre.
class RootView extends WatchUi.View {

    private var _timer as Timer.Timer = new Timer.Timer();
    private var _fonts as Dictionary<Number, Graphics.FontType> = {} as Dictionary<Number, Graphics.FontType>;
    private var _w as Number = 416;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        _timer.start(method(:onTick), 1000, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTick() as Void {
        if (getApp().mode == MODE_MATCH) {
            WatchUi.requestUpdate(); // chrono, fin d'une annonce
        }
    }

    private function u(n as Number) as Number {
        return n * _w / 416;
    }

    // Police système Roboto à la taille voulue (en points de grille).
    private function font(size as Number) as Graphics.FontType {
        var f = _fonts[size];
        if (f == null) {
            if (Graphics has :getVectorFont) {
                f = Graphics.getVectorFont({ :face => ["RobotoRegular", "RobotoCondensedRegular"] as Array<String>, :size => u(size) });
            }
            if (f == null) {
                f = size >= 100 ? Graphics.FONT_NUMBER_THAI_HOT : (size >= 40 ? Graphics.FONT_LARGE : (size >= 28 ? Graphics.FONT_SMALL : Graphics.FONT_XTINY));
            }
            _fonts[size] = f;
        }
        return f;
    }

    private function text(dc as Graphics.Dc, x as Number, y as Number, size as Number, s as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(u(x), u(y), font(size), s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function pill(dc as Graphics.Dc, x as Number, y as Number, w as Number, h as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(u(x), u(y), u(w), u(h), u(h) / 2);
    }

    // Icône tracée au trait, centrée en (x, y) dans un carré de côté s (points de grille).
    private function icon(dc as Graphics.Dc, id as Number, x as Number, y as Number, s as Number, color as Number) as Void {
        var cx = u(x);
        var cy = u(y);
        var k = u(s);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(k > 30 ? 4 : 3);
        if (id == ICON_PLAY) {
            dc.fillPolygon([[cx - k * 30 / 100, cy - k * 40 / 100], [cx + k * 40 / 100, cy], [cx - k * 30 / 100, cy + k * 40 / 100]] as Array<Graphics.Point2D>);
        } else if (id == ICON_CHECK) {
            dc.drawLine(cx - k * 38 / 100, cy + k * 2 / 100, cx - k * 10 / 100, cy + k * 30 / 100);
            dc.drawLine(cx - k * 10 / 100, cy + k * 30 / 100, cx + k * 40 / 100, cy - k * 28 / 100);
        } else if (id == ICON_FLAG) {
            dc.drawLine(cx - k * 28 / 100, cy - k * 42 / 100, cx - k * 28 / 100, cy + k * 45 / 100);
            dc.drawLine(cx - k * 28 / 100, cy - k * 40 / 100, cx + k * 30 / 100, cy - k * 40 / 100);
            dc.drawLine(cx + k * 30 / 100, cy - k * 40 / 100, cx + k * 18 / 100, cy - k * 20 / 100);
            dc.drawLine(cx + k * 18 / 100, cy - k * 20 / 100, cx + k * 30 / 100, cy);
            dc.drawLine(cx + k * 30 / 100, cy, cx - k * 28 / 100, cy);
        } else if (id == ICON_TRASH) {
            dc.drawLine(cx - k * 35 / 100, cy - k * 25 / 100, cx + k * 35 / 100, cy - k * 25 / 100);
            dc.drawLine(cx - k * 12 / 100, cy - k * 40 / 100, cx + k * 12 / 100, cy - k * 40 / 100);
            dc.drawLine(cx - k * 25 / 100, cy - k * 25 / 100, cx - k * 20 / 100, cy + k * 42 / 100);
            dc.drawLine(cx + k * 25 / 100, cy - k * 25 / 100, cx + k * 20 / 100, cy + k * 42 / 100);
            dc.drawLine(cx - k * 20 / 100, cy + k * 42 / 100, cx + k * 20 / 100, cy + k * 42 / 100);
        } else if (id == ICON_UP || id == ICON_DOWN) {
            var d = id == ICON_UP ? -1 : 1;
            dc.drawLine(cx - k * 35 / 100, cy - d * k * 18 / 100, cx, cy + d * k * 18 / 100);
            dc.drawLine(cx, cy + d * k * 18 / 100, cx + k * 35 / 100, cy - d * k * 18 / 100);
        } else if (id == ICON_HELP) {
            dc.setPenWidth(2);
            dc.drawCircle(cx, cy, k * 48 / 100);
            dc.drawText(cx, cy, font(s * 3 / 4), "?", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (id == ICON_TROPHY) {
            dc.fillPolygon([[cx - k * 28 / 100, cy - k * 42 / 100], [cx + k * 28 / 100, cy - k * 42 / 100], [cx + k * 24 / 100, cy - k * 10 / 100],
                [cx + k * 10 / 100, cy + k * 8 / 100], [cx - k * 10 / 100, cy + k * 8 / 100], [cx - k * 24 / 100, cy - k * 10 / 100]] as Array<Graphics.Point2D>);
            dc.setPenWidth(3);
            dc.drawCircle(cx - k * 30 / 100, cy - k * 24 / 100, k * 13 / 100);
            dc.drawCircle(cx + k * 30 / 100, cy - k * 24 / 100, k * 13 / 100);
            dc.fillRectangle(cx - k * 4 / 100, cy + k * 8 / 100, k * 8 / 100, k * 22 / 100);
            dc.fillRectangle(cx - k * 20 / 100, cy + k * 30 / 100, k * 40 / 100, k * 9 / 100);
        }
        dc.setPenWidth(1);
    }

    // Icône suivie d'un mot, l'ensemble centré sur cx.
    private function iconLabel(dc as Graphics.Dc, id as Number, cx as Number, cy as Number, iconSize as Number, size as Number, s as String, color as Number) as Void {
        var f = font(size);
        var tw = dc.getTextWidthInPixels(s, f);
        var gap = id == ICON_NONE ? 0 : u(iconSize) + u(12);
        var left = u(cx) - (tw + gap) / 2;
        if (id != ICON_NONE) {
            icon(dc, id, (left + u(iconSize) / 2) * 416 / _w, cy, iconSize, color);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left + gap, u(cy), f, s, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function ball(dc as Graphics.Dc, x as Number, y as Number, r as Number) as Void {
        var cx = u(x);
        var cy = u(y);
        var k = u(r);
        dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, k);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawArc(cx - k * 15 / 10, cy, k * 11 / 10, Graphics.ARC_COUNTER_CLOCKWISE, 320, 40);
        dc.drawArc(cx + k * 15 / 10, cy, k * 11 / 10, Graphics.ARC_COUNTER_CLOCKWISE, 140, 220);
        dc.setPenWidth(1);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var app = getApp();
        var match = app.match;
        _w = dc.getWidth();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (app.mode == MODE_TUTO) {
            drawTuto(dc);
        } else if (app.mode == MODE_COURT) {
            drawCourt(dc);
        } else if (app.mode == MODE_SETUP) {
            drawSetup(dc);
        } else if (app.mode == MODE_LIST) {
            drawList(dc);
        } else if (app.mode == MODE_MATCH && match != null) {
            drawMatch(dc, match);
        } else if (app.mode == MODE_END && match != null) {
            drawEnd(dc, match);
        } else {
            drawHome(dc);
        }
    }

    // Accueil : le sport se choisit tout de suite, moitié haute ou moitié basse.
    private function drawHome(dc as Graphics.Dc) as Void {
        dc.setColor(C_FILL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, _w, _w / 2);
        dc.setColor(C_FILL2, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, _w / 2, _w, _w - _w / 2);
        sport(dc, Rez.Drawables.IconTennis, 110, "Tennis");
        sport(dc, Rez.Drawables.IconPadel, 306, "Padel");
        pill(dc, 138, 190, 140, 36, Graphics.COLOR_BLACK);
        text(dc, 208, 208, 20, "ARBITRO", C_TEXT);
        // Version installée : inscrite par la CI à partir du tag, « dev » pour une compilation locale.
        text(dc, 208, 388, 18, WatchUi.loadResource(Rez.Strings.AppVersion) as String, C_MUTED);
    }

    // Icône (image) suivie du nom du sport, l'ensemble centré.
    private function sport(dc as Graphics.Dc, rez as ResourceId, cy as Number, s as String) as Void {
        var bmp = WatchUi.loadResource(rez) as WatchUi.BitmapResource;
        var f = font(42);
        var gap = u(12);
        var left = _w / 2 - (bmp.getWidth() + gap + dc.getTextWidthInPixels(s, f)) / 2;
        dc.drawBitmap(left, u(cy) - bmp.getHeight() / 2, bmp);
        dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left + bmp.getWidth() + gap, u(cy), f, s, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Réglages : un seul choix à l'écran.
    private function drawSetup(dc as Graphics.Dc) as Void {
        var opts = Flow.options();
        var n = opts.size();
        var i = Flow.index < n ? Flow.index : 0;
        text(dc, 208, 52, 22, Flow.title(), C_MUTED);
        icon(dc, ICON_UP, 208, 94, 32, C_MUTED);
        text(dc, 208, 156, 44, opts[i][0], C_TEXT);
        text(dc, 208, 202, 23, opts[i][1], C_MUTED);
        icon(dc, ICON_DOWN, 208, 248, 32, C_MUTED);
        dc.setColor(C_FILL, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(u(208), u(322), u(36));
        icon(dc, ICON_CHECK, 208, 322, 36, C_TEXT);
        // points de position, sur le bord droit
        var y0 = 208 - (n - 1) * 11;
        for (var k = 0; k < n; k++) {
            dc.setColor(k == i ? C_TEXT : C_DOT, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(u(380), u(y0 + k * 22), u(5));
        }
    }

    // Pastille « toucher » : un anneau et un point.
    private function tapMark(dc as Graphics.Dc, x as Number, y as Number) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(u(x), u(y), u(28));
        dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(u(x), u(y), u(27));
        dc.setPenWidth(1);
        dc.fillCircle(u(x), u(y), u(12));
    }

    // Pastille d'un joueur. state : 2 = sert (pleine, verte), 3 = servira (cerclée de vert),
    // 1 = moi (cerclée de blanc), 0 = autre.
    private function chip(dc as Graphics.Dc, x as Number, y as Number, r as Number, label as String, state as Number) as Void {
        var cx = u(x);
        var cy = u(y);
        var k = u(r);
        if (state == 2) {
            dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, k);
        } else {
            dc.setColor(state == 3 ? C_ACCENT : (state == 1 ? C_TEXT : C_DOT), Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(state == 0 ? 2 : 3);
            dc.drawCircle(cx, cy, k - 1);
            dc.setPenWidth(1);
        }
        var size = label.length() > 1 ? r * 7 / 10 : r * 9 / 10;
        text(dc, x, y, size, label, state == 2 ? Graphics.COLOR_BLACK : (state == 3 ? C_ACCENT : (state == 1 ? C_TEXT : C_MUTED)));
    }

    // Libellé de la pastille d'un camp : côté 0 = gauche, 1 = droite.
    static function chipLabel(team as Number, side as Number, isDouble as Boolean, myPos as Number) as String {
        if (!isDouble) {
            return team == 0 ? "MOI" : "ADV";
        }
        if (team == 0 && side == myPos) {
            return "MOI";
        }
        return side == 0 ? "G" : "D";
    }

    // Côté (0 gauche, 1 droite) de la pastille d'un joueur : chez nous 0 = moi, 1 = partenaire.
    static function chipSide(team as Number, player as Number, myPos as Number) as Number {
        if (team == 0) {
            return player == 0 ? myPos : 1 - myPos;
        }
        return player;
    }

    // Position des deux pastilles de l'écran « Qui sert ? » (grille de 416).
    static function courtX(side as Number) as Number {
        return side == 0 ? 142 : 274;
    }

    // Position des pastilles de l'écran de début de match : camp 0 en haut, 1 en bas.
    static function firstX(side as Number, isDouble as Boolean) as Number {
        return isDouble ? (side == 0 ? 164 : 272) : 218;
    }

    static function firstY(team as Number) as Number {
        return team == 0 ? 132 : 276;
    }

    // Début du match : les deux camps sur un seul écran ; on touche le joueur qui sert le premier jeu.
    private function drawFirst(dc as Graphics.Dc) as Void {
        var isDouble = getApp().draft.isDouble;
        text(dc, 208, 50, 22, "Qui sert en premier ?", C_MUTED);
        dc.setColor(C_DOT, Graphics.COLOR_TRANSPARENT);
        for (var x = 50; x < 366; x += 14) {
            dc.fillRectangle(u(x), u(203), u(8), 3);
        }
        for (var t = 0; t < 2; t++) {
            text(dc, 66, firstY(t), 19, t == 0 ? "NOUS" : "ADV.", C_MUTED);
            for (var side = 0; side < (isDouble ? 2 : 1); side++) {
                var label = chipLabel(t, side, isDouble, Flow.myPos);
                var idx = isDouble ? t * 2 + side : t;
                chip(dc, firstX(side, isDouble), firstY(t), 44, label, idx == Flow.courtPick ? 3 : (label.equals("MOI") ? 1 : 0));
            }
        }
    }

    // « Qui sert ? » : les deux joueurs du camp qui va servir ; on touche le serveur.
    private function drawCourt(dc as Graphics.Dc) as Void {
        if (!Flow.courtInMatch) {
            drawFirst(dc);
            return;
        }
        var match = getApp().match;
        var pos = (Flow.courtInMatch && match != null) ? match.myPos : Flow.myPos;
        var t = Flow.courtTeam;
        text(dc, 208, 74, 34, t == 0 ? "Nous" : "Adversaires", C_TEXT);
        text(dc, 208, 120, 23, "Qui sert en premier ?", C_MUTED);
        var sel = chipSide(t, Flow.courtPick, pos);
        for (var side = 0; side < 2; side++) {
            var label = chipLabel(t, side, true, pos);
            chip(dc, courtX(side), COURT_Y, COURT_R, label, side == sel ? 3 : 0);
        }
        if (Flow.courtInMatch && match != null) {
            text(dc, 208, 318, 21, "Set " + (match.state().setIndex() + 1).toString(), C_MUTED);
        }
    }

    // Tuto du premier match : deux pages, un geste par page.
    private function drawTuto(dc as Graphics.Dc) as Void {
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        if (Flow.tutoPage == 0) {
            tapMark(dc, 124, 104);
            tapMark(dc, 124, 312);
            dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
            dc.drawText(u(170), u(104), font(40), "Nous", left);
            dc.drawText(u(170), u(312), font(40), "Adversaires", left);
            text(dc, 198, 208, 21, "Touchez pour marquer un point", C_MUTED);
        } else {
            dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(u(7));
            dc.drawLine(u(92), u(110), u(296), u(110));
            dc.drawLine(u(92), u(110), u(120), u(84));
            dc.drawLine(u(92), u(110), u(120), u(136));
            dc.setPenWidth(1);
            tapMark(dc, 296, 110);
            text(dc, 208, 185, 46, "Annuler", C_TEXT);
            text(dc, 198, 240, 21, "Balayez vers la gauche", C_MUTED);
            dc.setColor(C_FILL, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(u(208), u(326), u(36));
            icon(dc, ICON_CHECK, 208, 326, 36, C_TEXT);
        }
        for (var k = 0; k < 2; k++) {
            dc.setColor(k == Flow.tutoPage ? C_TEXT : C_DOT, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(u(380), u(197 + k * 22), u(5));
        }
    }

    // Géométrie des boutons d'une liste : [x, y, largeur, hauteur] sur la grille de 416.
    static function listRect(count as Number, i as Number) as Array<Number> {
        if (count >= 3) {
            if (i == 0) {
                return [68, 112, 280, 68] as Array<Number>;
            } else if (i == 1) {
                return [68, 188, 280, 58] as Array<Number>;
            } else if (i == 2) {
                return [88, 254, 240, 50] as Array<Number>;
            }
            return [118, 312, 180, 44] as Array<Number>;
        }
        return (i == 0 ? [58, 142, 300, 76] : [58, 234, 300, 76]) as Array<Number>;
    }

    private function drawList(dc as Graphics.Dc) as Void {
        var items = Flow.listItems();
        var n = items.size();
        if (Flow.list == Flow.LIST_PAUSE) {
            text(dc, 208, 46, 19, Flow.listTitle(), C_MUTED);
            text(dc, 208, 78, 34, formatDuration(getApp().recorder.elapsedSeconds()), C_TEXT);
        } else {
            text(dc, 208, 92, Flow.list == Flow.LIST_CONFIRM ? 34 : 24, Flow.listTitle(), Flow.list == Flow.LIST_CONFIRM ? C_TEXT : C_MUTED);
        }
        for (var i = 0; i < n; i++) {
            var r = listRect(n, i);
            var label = items[i];
            var isDelete = label.equals("Supprimer");
            var primary = i == 0 && !isDelete;
            var id = isDelete ? ICON_TRASH : (label.equals("Terminer") ? ICON_FLAG : (label.equals("Garder") ? ICON_CHECK : (label.equals("Aide") ? ICON_HELP : ICON_PLAY)));
            if (label.equals("Annuler le point")) {
                id = ICON_NONE;
            }
            pill(dc, r[0], r[1], r[2], r[3], primary ? C_FILL : C_DARK);
            if (i == Flow.focus) {
                dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(3);
                dc.drawRoundedRectangle(u(r[0]), u(r[1]), u(r[2]), u(r[3]), u(r[3]) / 2);
                dc.setPenWidth(1);
            }
            var size = r[3] >= 68 ? 29 : (r[3] >= 58 ? 26 : (r[3] >= 50 ? 22 : 20));
            iconLabel(dc, id, 208, r[1] + r[3] / 2, size, size, label, (i >= 2) ? C_MUTED : C_TEXT);
        }
    }

    private function drawMatch(dc as Graphics.Dc, match as Score.Match) as Void {
        var s = match.state();
        var cfg = match.config;
        var serving = match.serverTeam();
        var live = s.winner == -1;

        // les points : nous en haut, les adversaires en bas.
        // Une pastille par joueur, à gauche ou à droite selon son côté ; verte + balle = il sert.
        for (var t = 0; t < 2; t++) {
            var cy = t == 0 ? 90 : 326;
            var isServing = live && serving == t;
            text(dc, 208, t == 0 ? 100 : 306, 128, match.label(t), isServing ? C_ACCENT : C_TEXT);
            var serverSide = cfg.isDouble ? chipSide(t, match.teamServer(t), match.myPos) : 0;
            for (var side = 0; side < (cfg.isDouble ? 2 : 1); side++) {
                var label = chipLabel(t, side, cfg.isDouble, match.myPos);
                var state = (isServing && side == serverSide) ? 2 : (label.equals("MOI") ? 1 : 0);
                chip(dc, side == 0 ? 84 : 332, cy, 28, label, state);
            }
            if (isServing) {
                // la balle côté filet, près du serveur ; la flèche donne le côté du service
                // balle + flèche centrées sous (ou sur) la pastille du serveur
                var d = match.serveFromRight() ? 1 : -1;
                var bx = (serverSide == 0 ? 84 : 332) - d * 16;
                var by = t == 0 ? 146 : 270;
                ball(dc, bx, by, 15);
                dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(3);
                dc.drawLine(u(bx + d * 25), u(by - 9), u(bx + d * 34), u(by));
                dc.drawLine(u(bx + d * 34), u(by), u(bx + d * 25), u(by + 9));
                dc.setPenWidth(1);
            }
        }

        // moment clé : bandeau violet + un mot à la place du chrono
        var stake = match.stake();
        var word = null;
        var key = true;
        if (match.isDecisive() && stake[0] <= Score.STAKE_BREAK) {
            word = cfg.deuce == Score.DEUCE_STAR ? "STAR POINT" : (cfg.padel ? "PUNTO DE ORO" : "POINT DÉCISIF");
        } else if (stake[0] == Score.STAKE_MATCH) {
            word = "BALLE DE MATCH";
        } else if (stake[0] == Score.STAKE_SET) {
            word = "BALLE DE SET";
        } else if (stake[0] == Score.STAKE_BREAK) {
            word = "BREAK";
        } else {
            key = false;
            if (s.isSuper()) {
                word = "SUPER TIE-BREAK";
            } else if (s.inTB) {
                word = "TIE-BREAK";
            }
        }

        // bandeau central : sets (points) et jeux, ou une annonce passagère
        dc.setColor(key ? C_KEY : C_DARK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, u(176), _w, u(64));
        var msg = Announce.current();
        if (msg != null) {
            text(dc, 208, 208, 28, msg, key ? C_TEXT : C_ACCENT);
        } else {
            text(dc, 208, 208, 42, s.games(0).toString() + " – " + s.games(1).toString(), C_TEXT);
            dc.setPenWidth(2);
            for (var t = 0; t < 2; t++) {
                for (var k = 0; k < cfg.setsToWin; k++) {
                    var x = t == 0 ? 208 - 86 - k * 20 : 208 + 86 + k * 20;
                    dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
                    if (k < s.setsWon[t]) {
                        dc.fillCircle(u(x), u(208), u(6));
                    } else {
                        dc.drawCircle(u(x), u(208), u(5));
                    }
                }
            }
            dc.setPenWidth(1);
        }

        if (word != null) {
            text(dc, 208, 388, 20, word, key ? C_KEYTEXT : C_MUTED);
        } else {
            text(dc, 208, 388, 22, formatDuration(getApp().recorder.elapsedSeconds()), C_MUTED);
        }
    }

    private function drawEnd(dc as Graphics.Dc, match as Score.Match) as Void {
        var winner = match.state().winner;
        var title = winner == 0 ? "VICTOIRE" : (winner == 1 ? "DÉFAITE" : "MATCH ARRÊTÉ");
        if (winner == 0) {
            icon(dc, ICON_TROPHY, 208, 58, 44, C_ACCENT);
        }
        text(dc, 208, winner == 0 ? 98 : 80, 23, title, winner == 0 ? C_ACCENT : C_TEXT);
        var score = match.scoreText(false);
        if (score.length() == 0) {
            score = "0-0";
        }
        var size = score.length() <= 7 ? 64 : (score.length() <= 11 ? 44 : 32);
        text(dc, 208, 148, size, score, C_TEXT);
        text(dc, 208, 208, 22, formatDuration(getApp().recorder.elapsedSeconds()), C_MUTED);
        dc.setColor(C_FILL, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, u(250), _w, _w - u(250));
        iconLabel(dc, ICON_CHECK, 208, 306, 34, 30, "Enregistrer", C_TEXT);
    }
}

// Annonce passagère affichée dans le bandeau : jeu, set, changement de côté, point annulé.
module Announce {
    var _text as String or Null = null;
    var _until as Number = 0;

    function show(text as String, ms as Number) as Void {
        _text = text;
        _until = System.getTimer() + ms;
    }

    function clear() as Void {
        _text = null;
    }

    function current() as String or Null {
        if (_text != null && System.getTimer() > _until) {
            _text = null;
        }
        return _text;
    }
}

// Appuis bruts uniquement (InputDelegate) : avec un BehaviorDelegate, la montre traduirait
// d'abord chaque geste en « comportement » et les moitiés d'écran ne recevraient rien.
class RootDelegate extends WatchUi.InputDelegate {

    private var _lastInput as Number = 0;

    function initialize() {
        InputDelegate.initialize();
    }

    private function point(t as Number) as Void {
        var app = getApp();
        var match = app.match;
        var now = System.getTimer();
        if (match == null || now - _lastInput < 250) {
            return; // évite le double appui accidentel
        }
        _lastInput = now;
        match.addPoint(t);
        app.persist();
        var s = match.state();
        var who = s.eventTeam == 0 ? "NOUS" : "ADV.";
        Announce.clear();
        if (s.event == Score.EV_SET) {
            Announce.show("SET " + who, 1900);
        } else if (s.event == Score.EV_GAME) {
            Announce.show(s.changeEnds ? "JEU " + who + " · CÔTÉ" : "JEU " + who, 1900);
        } else if (s.changeEnds) {
            Announce.show("CHANGEZ DE CÔTÉ", 1900);
        }
        buzz(s.event != Score.EV_POINT);

        if (s.winner != -1) {
            app.recorder.pause();
            app.mode = MODE_END;
        } else {
            Flow.askServerIfNeeded();
        }
        WatchUi.requestUpdate();
    }

    private function undo() as Void {
        var app = getApp();
        var match = app.match;
        if (match == null) {
            return;
        }
        if (app.mode == MODE_END) {
            if (match.state().winner == -1) {
                return;
            }
            // revenir sur une balle de match mal saisie
            app.mode = MODE_MATCH;
            app.recorder.resume();
        }
        if (match.undo()) {
            app.persist();
            Announce.show("POINT ANNULÉ", 1400);
            buzz(false);
        }
        WatchUi.requestUpdate();
    }

    private function pause() as Void {
        getApp().recorder.pause();
        Flow.openList(Flow.LIST_PAUSE);
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        var mode = getApp().mode;
        var up = key == WatchUi.KEY_UP;
        var down = key == WatchUi.KEY_DOWN;
        var ok = key == WatchUi.KEY_ENTER;
        var esc = key == WatchUi.KEY_ESC;
        if (mode == MODE_COURT) {
            var isDouble = getApp().draft.isDouble;
            if (up || down) {
                Flow.courtMove(up ? -1 : 1);
            } else if (Flow.courtInMatch) {
                Flow.courtChoose(Flow.courtPick); // en cours de match, un serveur est toujours choisi
            } else if (ok) {
                if (Flow.courtPick >= 0) {
                    Flow.courtChooseFirst(isDouble ? Flow.courtPick / 2 : Flow.courtPick, isDouble ? Flow.courtPick % 2 : 0);
                }
            } else if (esc) {
                Flow.openStep(isDouble ? Flow.STEP_POS : Flow.STEP_FORMAT);
            }
        } else if (mode == MODE_TUTO) {
            if (up) {
                Flow.tutoMove(-1);
            } else if (esc) {
                Flow.closeTuto(); // Retour : passer
            } else {
                Flow.tutoMove(1);
            }
        } else if (mode == MODE_HOME) {
            if (up) {
                Flow.chooseSport(false);
            } else if (down) {
                Flow.chooseSport(true);
            } else {
                return false; // Retour quitte l'app
            }
        } else if (mode == MODE_SETUP) {
            if (up) {
                Flow.move(-1);
            } else if (down) {
                Flow.move(1);
            } else if (ok) {
                Flow.select();
            } else if (esc) {
                return Flow.back();
            }
        } else if (mode == MODE_MATCH) {
            if (up) {
                point(0);
            } else if (down) {
                point(1);
            } else {
                pause(); // Start, Retour ou Menu : jamais de sortie de l'app en plein match
            }
        } else if (mode == MODE_LIST) {
            if (up) {
                Flow.moveFocus(-1);
            } else if (down) {
                Flow.moveFocus(1);
            } else if (ok) {
                Flow.listSelect(Flow.focus);
            } else if (esc) {
                Flow.listBack();
            }
        } else {
            if (ok) {
                Flow.saveActivity();
            } else if (esc) {
                Flow.openList(Flow.LIST_END);
            }
        }
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var mode = getApp().mode;
        var h = System.getDeviceSettings().screenHeight;
        var y = clickEvent.getCoordinates()[1] * 416 / h; // sur la grille de 416
        if (mode == MODE_COURT) {
            var x = clickEvent.getCoordinates()[0] * 416 / h;
            var match = getApp().match;
            var pos = (Flow.courtInMatch && match != null) ? match.myPos : Flow.myPos;
            if (!Flow.courtInMatch) {
                var isDouble = getApp().draft.isDouble;
                for (var t = 0; t < 2; t++) {
                    for (var side = 0; side < (isDouble ? 2 : 1); side++) {
                        var fx = x - RootView.firstX(side, isDouble);
                        var fy = y - RootView.firstY(t);
                        if (fx * fx + fy * fy <= 52 * 52) {
                            Flow.courtChooseFirst(t, side);
                            return true;
                        }
                    }
                }
                return true;
            }
            // seul un toucher sur une pastille compte : un appui de point machinal ne choisit rien
            for (var side = 0; side < 2; side++) {
                var dx = x - RootView.courtX(side);
                var dy = y - COURT_Y;
                if (dx * dx + dy * dy <= 58 * 58) {
                    Flow.courtChoose(Flow.courtTeam == 0 ? (side == pos ? 0 : 1) : side);
                    break;
                }
            }
        } else if (mode == MODE_TUTO) {
            Flow.tutoMove(1);
        } else if (mode == MODE_HOME) {
            Flow.chooseSport(y >= 208);
        } else if (mode == MODE_SETUP) {
            if (y < 120) {
                Flow.move(-1);
            } else if (y >= 226 && y < 274) {
                Flow.move(1);
            } else {
                Flow.select();
            }
        } else if (mode == MODE_MATCH) {
            point(y < 208 ? 0 : 1);
        } else if (mode == MODE_LIST) {
            var n = Flow.listItems().size();
            for (var i = 0; i < n; i++) {
                var r = RootView.listRect(n, i);
                if (y >= r[1] - 4 && y < r[1] + r[3] + 4) {
                    Flow.listSelect(i);
                    break;
                }
            }
        } else if (y >= 250) {
            Flow.saveActivity();
        }
        return true;
    }

    // En match : balayage vers la gauche = annuler le dernier point.
    // (Vers la droite, la montre envoie « Retour » : c'est Pause.)
    // Dans les réglages : balayage vertical = choix suivant ou précédent.
    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        var dir = swipeEvent.getDirection();
        var mode = getApp().mode;
        var lateral = dir == WatchUi.SWIPE_LEFT || dir == WatchUi.SWIPE_RIGHT;
        if (mode == MODE_HOME) {
            return false;
        }
        if (mode == MODE_TUTO) {
            if (dir == WatchUi.SWIPE_UP) {
                Flow.tutoMove(1);
            } else if (dir == WatchUi.SWIPE_DOWN) {
                Flow.tutoMove(-1);
            }
        } else if (mode == MODE_SETUP) {
            if (dir == WatchUi.SWIPE_UP) {
                Flow.move(1);
            } else if (dir == WatchUi.SWIPE_DOWN) {
                Flow.move(-1);
            }
        } else if ((mode == MODE_MATCH || mode == MODE_END) && lateral) {
            undo();
        }
        return true;
    }
}
