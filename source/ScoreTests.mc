import Toybox.Lang;
import Toybox.Test;

// Tests du moteur de score : mêmes cas que l'app téléphone.
// À lancer depuis VS Code avec « Monkey C: Run Tests ».
(:test)
module ScoreTests {

    function config(preset as String) as Score.Config {
        var c = new Score.Config();
        if (preset.equals("super")) {
            c.superFinal = true;
        } else if (preset.equals("sansav")) {
            c.superFinal = true;
            c.deuce = Score.DEUCE_GOLDEN;
        } else if (preset.equals("oro")) {
            c.padel = true;
            c.isDouble = true;
            c.deuce = Score.DEUCE_GOLDEN;
        } else if (preset.equals("star")) {
            c.padel = true;
            c.isDouble = true;
            c.deuce = Score.DEUCE_STAR;
        }
        return c;
    }

    // "0" = point pour nous, "1" = point pour eux
    function play(m as Score.Match, seq as String) as Score.Match {
        var chars = seq.toCharArray();
        for (var i = 0; i < chars.size(); i++) {
            m.addPoint(chars[i] == '1' ? 1 : 0);
        }
        return m;
    }

    // un jeu blanc par caractère
    function games(seq as String) as String {
        var out = "";
        var chars = seq.toCharArray();
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i].toString();
            out = out + c + c + c + c;
        }
        return out;
    }

    function match(preset as String, seq as String) as Score.Match {
        return play(new Score.Match(config(preset)), seq);
    }

    (:test)
    function pointsThenGame(logger as Logger) as Boolean {
        var m = match("classique", "000");
        Test.assertEqual(m.label(0), "40");
        Test.assertEqual(m.label(1), "0");
        m.addPoint(0);
        var s = m.state();
        Test.assertEqual(s.games(0), 1);
        Test.assertEqual(s.event, Score.EV_GAME);
        Test.assert(s.changeEnds);
        return true;
    }

    (:test)
    function deuceAndAdvantage(logger as Logger) as Boolean {
        var m = match("classique", "000111");
        Test.assert(m.isDeuce());
        Test.assert(!m.isDecisive());
        m.addPoint(1);
        Test.assertEqual(m.label(1), "AV");
        Test.assertEqual(m.label(0), "40");
        m.addPoint(0);
        Test.assert(m.isDeuce());
        play(m, "11");
        Test.assertEqual(m.state().games(1), 1);
        return true;
    }

    (:test)
    function goldenPoint(logger as Logger) as Boolean {
        var m = match("sansav", "000111");
        Test.assert(m.isDecisive());
        m.addPoint(1);
        Test.assertEqual(m.state().games(1), 1);
        return true;
    }

    (:test)
    function starPoint(logger as Logger) as Boolean {
        var m = match("star", "000111");
        Test.assert(m.isDeuce());
        Test.assert(!m.isDecisive());
        play(m, "01");   // 2e égalité
        Test.assert(!m.isDecisive());
        play(m, "10");   // 3e égalité
        Test.assert(m.isDecisive());
        m.addPoint(1);
        Test.assertEqual(m.state().games(1), 1);
        // un avantage converti avant la 3e égalité gagne normalement
        Test.assertEqual(match("star", "00011100").state().games(0), 1);
        return true;
    }

    (:test)
    function stakes(logger as Logger) as Boolean {
        var st = match("classique", "111").stake();
        Test.assertEqual(st[0], Score.STAKE_BREAK);
        Test.assertEqual(st[1], 1);
        st = match("classique", games("00000") + "000").stake();
        Test.assertEqual(st[0], Score.STAKE_SET);
        st = match("classique", games("000000") + games("00000") + "000").stake();
        Test.assertEqual(st[0], Score.STAKE_MATCH);
        Test.assertEqual(st[1], 0);
        return true;
    }

    (:test)
    function tiebreak(logger as Logger) as Boolean {
        var pre = games("010101010101"); // 6-6
        var m = match("classique", pre);
        Test.assert(m.state().inTB);
        Test.assertEqual(m.serverTeam(), 0);
        m.addPoint(0);
        Test.assertEqual(m.serverTeam(), 1);
        m.addPoint(0);
        Test.assertEqual(m.serverTeam(), 1);
        m.addPoint(0);
        Test.assertEqual(m.serverTeam(), 0);
        play(m, "111");
        Test.assert(m.state().changeEnds); // tous les 6 points
        play(m, "0000");
        Test.assertEqual(m.scoreText(false), "7-6(3)");
        Test.assertEqual(m.serverTeam(), 1); // eux servent en premier au set suivant
        Test.assert(m.state().changeEnds);
        // deux points d'écart
        var long = match("classique", pre + "000000" + "111111" + "0");
        Test.assert(long.state().inTB);
        Test.assertEqual(long.label(0), "7");
        return true;
    }

    (:test)
    function setWithoutTiebreak(logger as Logger) as Boolean {
        var c = config("classique");
        c.tiebreak = false;
        var m = play(new Score.Match(c), games("010101010101"));
        Test.assert(!m.state().inTB);
        play(m, games("00"));
        Test.assertEqual(m.scoreText(false), "8-6");
        Test.assertEqual(m.state().setsWon[0], 1);
        return true;
    }

    (:test)
    function superTiebreak(logger as Logger) as Boolean {
        var m = match("super", games("000000") + games("111111"));
        Test.assert(m.state().isSuper());
        play(m, "000000000");
        Test.assertEqual(m.state().winner, -1);
        Test.assertEqual(m.stake()[0], Score.STAKE_MATCH);
        play(m, "11111110");
        Test.assertEqual(m.state().winner, 0);
        Test.assertEqual(m.scoreText(false), "6-0 0-6 10-7");
        return true;
    }

    (:test)
    function matchEndIgnoresExtraPoints(logger as Logger) as Boolean {
        var m = match("classique", games("111111") + games("111111") + "0000");
        Test.assertEqual(m.state().winner, 1);
        Test.assertEqual(m.state().setsWon[1], 2);
        Test.assertEqual(m.points.size(), 48);
        return true;
    }

    (:test)
    function doublesServerPerSet(logger as Logger) as Boolean {
        var m = new Score.Match(config("oro"));
        m.setOurFirstServer(0, 1); // set 1 : partenaire
        Test.assertEqual(m.serverTeam(), 0);
        Test.assertEqual(m.ourServer(), 1);
        play(m, games("00"));
        Test.assertEqual(m.serverTeam(), 0);
        Test.assertEqual(m.ourServer(), 0); // notre 2e jeu de service : moi
        play(m, games("0000"));             // 6-0, set 2
        Test.assertEqual(m.state().setIndex(), 1);
        Test.assertEqual(m.ourServer(), 1); // sans choix : comme au set précédent
        m.setOurFirstServer(1, 0);
        Test.assertEqual(m.ourServer(), 0);
        return true;
    }

    (:test)
    function serveSide(logger as Logger) as Boolean {
        var m = new Score.Match(config("oro"));
        Test.assert(m.serveFromRight());
        m.addPoint(0);
        Test.assert(!m.serveFromRight());
        m.addPoint(1);
        Test.assert(m.serveFromRight());
        return true;
    }

    (:test)
    function undoAcrossSet(logger as Logger) as Boolean {
        var m = match("classique", games("000000"));
        Test.assertEqual(m.state().setsWon[0], 1);
        Test.assert(m.undo());
        Test.assertEqual(m.state().setsWon[0], 0);
        Test.assertEqual(m.label(0), "40");
        Test.assertEqual(m.stake()[0], Score.STAKE_SET);
        Test.assert(!(new Score.Match(config("classique"))).undo());
        return true;
    }

    (:test)
    function opponentsServer(logger as Logger) as Boolean {
        var m = new Score.Match(config("oro"));
        Test.assert(!m.hasFirstServer(1, 0));
        m.setFirstServer(1, 0, 1);          // chez eux : le joueur de droite commence
        Test.assertEqual(m.teamServer(0), 0); // chez nous, par défaut : moi
        play(m, games("0"));                // 2e jeu : ils servent
        Test.assertEqual(m.serverTeam(), 1);
        Test.assertEqual(m.teamServer(1), 1);
        play(m, games("00"));               // 4e jeu : leur autre joueur
        Test.assertEqual(m.serverTeam(), 1);
        Test.assertEqual(m.teamServer(1), 0);
        play(m, games("000"));              // 6-0, set 2 : sans choix, comme au set précédent
        Test.assertEqual(m.firstServer(1, 1), 1);
        Test.assert(m.hasFirstServer(1, 0));
        Test.assert(!m.hasFirstServer(1, 1));
        m.setFirstServer(1, 1, 0);
        Test.assertEqual(m.firstServer(1, 1), 0);
        m.myPos = 1;
        var back = Score.fromStorage(m.toStorage() as Dictionary);
        Test.assert(back != null);
        if (back != null) {
            Test.assertEqual(back.myPos, 1);
            Test.assertEqual(back.firstServer(1, 0), 1);
            Test.assertEqual(back.firstServer(1, 1), 0);
        }
        return true;
    }

    (:test)
    function storageRoundTrip(logger as Logger) as Boolean {
        var m = match("star", games("0101") + "011");
        m.setOurFirstServer(0, 1);
        var back = Score.fromStorage(m.toStorage() as Dictionary);
        Test.assert(back != null);
        if (back != null) {
            Test.assertEqual(back.scoreText(false), m.scoreText(false));
            Test.assertEqual(back.label(1), m.label(1));
            Test.assertEqual(back.config.deuce, Score.DEUCE_STAR);
            Test.assertEqual(back.ourServer(), m.ourServer());
        }
        return true;
    }
}
