// Provisorische Enter-Taste (ISO/QWERTZ) für Samsung 700G7A (Series 7 Gamer)
// Rastet NICHT ein: liegt lose im Tastaturausschnitt auf der Gummiglocke
// und drückt diese über einen Stempel.
//
// ACHTUNG: Mit (*) markierte Werte sind Schätzungen nach ISO-Raster (19,05 mm)
// und müssen am Laptop nachgemessen werden.
//
// Koordinaten: Draufsicht, Ursprung = untere rechte Ecke der Taste,
// Taste geht nach links (-x) und hinten (+y).

$fn = 64;

/* [Ausgabe] */
teil = "taste"; // [taste, federtaste, schablone, federn, ansicht, federansicht]

/* [Ausschnitt im Gehäuse] */
ausschnitt_b_oben  = 25.0;  // "+"-Taste bis Rand (Schablone 1 mit 25,0 passte ohne Spiel)
ausschnitt_b_unten = 20.2;  // "#"-Taste bis Rand (Schablone 1 mit 20,2 ging gerade so rein)
ausschnitt_t       = 38.5;  // Backspace bis Shift, gemessen
ausschnitt_t_oben  = 19.5;  // Backspace bis Oberkante "#"-Taste (Foto: ca. 19,4)
spiel              = 0.8;   // Spalt pro Seite (Schablone 2: 0,8 mm einseitig sah richtig aus)

/* [Höhen] */
mechanik_h = 0.7;  // zusammengeklappte Plastikmechanik auf dem Blech, gemessen
glocke_h   = mechanik_h + 3.0; // Oberkante Gummiglocke über dem Blech, gemessen
glocke_d   = 3.6;  // Durchmesser der Glocke oben, gemessen
hub        = 3.0;  // Tastenhub, gemessen (5,5 -> 2,5 mm)
taste_ueber_glocke = 1.76; // Oberseite bei 5,46 mm (Nachbartasten 5,5), Raster 0,2 + n * 0,12
platte_h   = 1.16; // Dicke der Deckplatte (0,2 + 8 * 0,12)
boden_luft = 0.36; // Restluft zwischen Rand und Mechanik bei voll gedrückter Taste
blech_luft = 0.34; // Restluft zwischen tiefem Rand und Blech bei voll gedrückter Taste

/* [Mechanik, aus Foto ausgemessen (ca. +-0,3 mm)] */
// [rechts, links, unten, oben] ab rechtem Rand des Ausschnitts bzw. ab Shift-Taste
mech_oben  = [1.5, 23.0, 23.0, 37.0];
mech_unten = [2.9, 17.0, 6.2, 23.5];
mech_luft  = 0.6;

/* [Stempel auf der Gummiglocke] */
glocke_re = 11.5;  // Mitte der Glocke ab rechtem Rand des Ausschnitts (Schablone 2)
glocke_un = 18.9;  // Mitte der Glocke ab Shift-Taste (Schablone 2)
stempel_d = 6.0;    // muss in das Loch der Mechanik (ca. 6,9) eintauchen
mulde_d   = 4.0;    // Mulde zentriert die Glocke (3,6)
mulde_t   = 0.24;   // 0 = flacher Stempel

/* [Federn] */
// Blattfedern, liegend gedruckt, in der Mitte unter die Deckplatte geklebt.
// Je eine links und rechts vom Stempel; vorderer Fuß auf dem Blech,
// hinterer Fuß auf der flach liegenden Mechanik.
federn      = [[0.50, 2.4], [0.58, 2.8]]; // [Dicke, Breite]: weich, hart
feder_x     = [-3.5, -15.4]; // Mitte der Federn in der Taste, zwischen Rand und Stempel
feder_vorn  = 2.3;           // Fuß vorn (Shift), ab unterer Tastenkante
feder_klebe = [15, 19];      // Klebefläche
feder_hinten = 32.3;         // Fuß hinten, vor den Haken der Mechanik
feder_luft  = 0.1;           // Abstand der Füße in Ruhelage, Glocke trägt

/* [Federtaste: Federn angedruckt, Druck hochkant auf der rechten Kante] */
ft_dicke   = 0.45;  // eine Druckbahn
ft_steg    = 2.4;   // Breite der Federstege
ft_links   = 16.0;  // linke Kante der Federn ab rechter Tastenkante
ft_vorn    = [2.6, 14.9];  // Fuß, Wurzel
ft_hinten  = [33.5, 21.3]; // Fuß, Wurzel
ft_fuss    = 1.5;   // Breite des Querstegs am Fuß
ft_tasche  = 0.3;   // Freiraum in der Deckplatte, damit die Wurzel nicht verschmilzt
ft_symbol  = 0.3;   // Gravurtiefe, hinter dem Pfeil liegt die Tasche

/* [Schablone] */
schablone_h = 0.8;
schablone_loch_d = 7;
griff_b     = 12;   // Griffsteg zum Herausziehen
griff_d     = 2.4;
griff_h     = 10;   // über der Platte
griff_y     = 6;    // Mitte ab unterer Tastenkante, frei vom Fadenkreuz

/* [Form] */
ecke_r  = 1.5;  // Eckenradius
rand_b  = 1.2;  // Wandstärke des umlaufenden Randes
flanke  = 1.2;  // Einzug der Oberseite durch schräge Flanken wie bei den Nachbartasten
schicht = 0.12; // Schichthöhe, Flanken werden in diesen Stufen aufgebaut
schicht_1 = 0.2;
symbol  = true; // Enter-Pfeil eingraviert
symbol_tiefe = 0.44;

b_oben  = ausschnitt_b_oben  - 2 * spiel;
b_unten = ausschnitt_b_unten - 2 * spiel;
t_ges   = ausschnitt_t       - 2 * spiel;
t_oben  = ausschnitt_t_oben  - 2 * spiel;

// Glockenmitte relativ zur Taste (Ursprung = untere rechte Tastenecke)
glocke_x = -(glocke_re - spiel);
glocke_y = glocke_un - spiel;

z_oben = glocke_h + taste_ueber_glocke; // Oberseite in Ruhelage über Blech
z_rand = mechanik_h + hub + boden_luft; // Unterkante Rand über der Mechanik, Ruhelage
z_tief = hub + blech_luft;              // Unterkante Rand neben der Mechanik, Ruhelage

assert(taste_ueber_glocke >= platte_h, "Stempel hätte negative Länge");
assert(z_rand < z_oben - platte_h, "Kein Platz für den Rand");

module umriss_eckig() {
    translate([-b_unten, 0]) square([b_unten, t_ges]);
    translate([-b_oben, t_ges - t_oben]) square([b_oben, t_oben]);
}

// Ecken gerundet, Außenmaße bleiben erhalten
module umriss() {
    offset(r = -ecke_r / 2) offset(r = ecke_r / 2)   // Innenecke
        offset(r = ecke_r) offset(delta = -ecke_r) umriss_eckig();
}

module pfeil() {
    translate([-b_unten / 2, t_ges - t_oben / 2]) {
        translate([-3, -1.4]) square([6.5, 0.8]);
        translate([2.7, -1.4]) square([0.8, 4]);
        polygon([[-4.5, -1], [-2.2, 0.7], [-2.2, -2.7]]);
    }
}

module mechanik_2d() {
    for (m = [mech_oben, mech_unten])
        translate([spiel - m[1], m[2] - spiel])
            square([m[1] - m[0], m[3] - m[2]]);
}

// Tiefe ab Oberseite -> Einzug der Flanke
function einzug(t) = flanke * (1 - t / (z_oben - z_tief));

// Schrägwandiger Körper von der Oberseite bis Tiefe t_max, schichtweise
module koerper(t_max, wand = 0) {
    n = round((t_max - schicht_1) / schicht);
    for (i = [0 : n]) {
        t0 = i == 0 ? 0 : schicht_1 + (i - 1) * schicht;
        t1 = schicht_1 + i * schicht;
        translate([0, 0, z_oben - t1])
            linear_extrude(t1 - t0 + (i == 0 ? 0 : 0.01))
                offset(r = 0.8) offset(delta = -einzug(t1) - wand - 0.8) umriss(); // Ecken bleiben rund
    }
}

// Gebrauchslage, z = 0 ist das Tastaturblech
module taste() {
    difference() {
        union() {
            difference() {
                koerper(z_oben - z_tief);
                // Hohlraum unter der Deckplatte
                intersection() {
                    translate([0, 0, z_tief]) koerper_innen();
                    translate([-50, -5, z_tief - 1])
                        cube([60, 60, z_oben - platte_h - z_tief + 1]);
                }
                // Rand über der Mechanik kürzen, dünne Reste entfernen
                translate([0, 0, z_tief - 1])
                    linear_extrude(z_rand - z_tief + 1) difference() {
                        translate([-50, -5]) square([60, 60]);
                        offset(delta = 0.25) offset(delta = -0.25) difference() {
                            umriss();
                            offset(delta = mech_luft) mechanik_2d();
                        }
                    }
            }
            // Stempel
            translate([glocke_x, glocke_y, glocke_h - mulde_t])
                cylinder(h = z_oben - platte_h / 2 - glocke_h + mulde_t, d = stempel_d);
        }
        if (mulde_t > 0)
            translate([glocke_x, glocke_y, glocke_h - mulde_t - 1])
                cylinder(h = mulde_t + 1, d = mulde_d);
        if (symbol)
            translate([0, 0, z_oben - symbol_tiefe])
                linear_extrude(symbol_tiefe + 1) pfeil();
    }
}

module koerper_innen() {
    translate([0, 0, -z_tief - 0.005]) koerper(z_oben - z_tief, rand_b);
    translate([0, 0, -1]) linear_extrude(1.02) offset(delta = -rand_b) umriss();
}

// Passprobe: Umriss, Loch an der angenommenen Glockenmitte und Griff
module schablone() {
    linear_extrude(schablone_h) difference() {
        umriss();
        translate([glocke_x, glocke_y]) {
            circle(d = schablone_loch_d);
            // Fadenkreuz: Versatz zur Glocke direkt ablesbar
            square([schablone_loch_d + 5, 0.8], center = true);
            square([0.8, schablone_loch_d + 5], center = true);
        }
    }
    // Griff mit 45°-Fuß, damit er nicht abbricht
    translate([-b_unten / 2, griff_y, 0]) {
        translate([-griff_b / 2, -griff_d / 2, 0])
            cube([griff_b, griff_d, schablone_h + griff_h]);
        translate([-griff_b / 2, 0, schablone_h - 0.01])
            rotate([90, 0, 90]) linear_extrude(griff_b)
                polygon([[-griff_d / 2 - 1.5, 0], [griff_d / 2 + 1.5, 0],
                         [griff_d / 2, 1.5], [-griff_d / 2, 1.5]]);
    }
}

// Seitenprofil: x = Tastentiefe, y = 0 ist die Unterseite der Deckplatte.
// Arme folgen der Biegelinie und liegen gedrückt flach an.
module feder_profil(t) {
    z_platte = z_oben - platte_h;
    vorn   = z_platte - t - feder_luft;
    hinten = vorn - mechanik_h;
    function biegung(u) = (3 * u * u - u * u * u) / 2;
    n = 24;
    lv = feder_klebe[0] - feder_vorn;
    lh = feder_hinten - feder_klebe[1];
    punkte = concat(
        [for (i = [n : -1 : 0]) [feder_klebe[0] - lv * i / n, -t / 2 - vorn * biegung(i / n)]],
        [for (i = [0 : n]) [feder_klebe[1] + lh * i / n, -t / 2 - hinten * biegung(i / n)]]);
    for (i = [0 : len(punkte) - 2])
        hull() {
            translate(punkte[i]) circle(d = t, $fn = 24);
            translate(punkte[i + 1]) circle(d = t, $fn = 24);
        }
}

module feder(f) linear_extrude(f[1]) feder_profil(f[0]);

// Druckplatte: vorne 2 weiche (schmal), hinten 2 harte (breit)
module federn_druck() {
    for (i = [0 : len(federn) - 1], j = [0, 1])
        translate([0, (2 * i + j) * 8, 0]) feder(federn[i]);
}

// ---- Federtaste ----
z_platte = z_oben - platte_h;

// Körper wie koerper(), aber rechte Flanke senkrecht (steht beim Druck auf dem Bett)
module ft_koerper() {
    t_max = z_oben - z_tief;
    n = 20;
    for (i = [0 : n - 1]) {
        t1 = (i + 1) * t_max / n;
        translate([0, 0, z_oben - t1]) linear_extrude(t_max / n + (i == 0 ? 0 : 0.01))
            for (dx = [0, einzug(t1)]) translate([dx, 0])
                offset(r = 0.8) offset(delta = -einzug(t1) - 0.8) umriss();
    }
}

// Ein Federarm als Blatt über die ganze Breite, w = [Fuß, Wurzel]
module ft_arm(w, boden) {
    n = 24;
    s = sign(w[1] - w[0]);
    l = abs(w[1] - w[0]);
    z0 = z_platte + ft_tasche - ft_dicke / 2 - 0.3;  // Mittellinie an der Wurzel
    z1 = boden + feder_luft + ft_dicke / 2;          // Mittellinie am Fuß
    function pt(i) = let (u = i / n)
        [w[1] - s * l * u, z0 - (z0 - z1) * (3 * u * u - u * u * u) / 2];
    difference() {
        translate([-ft_links, 0, 0]) rotate([90, 0, 90]) linear_extrude(ft_links) {
            for (i = [0 : n - 1]) hull() {
                translate(pt(i)) circle(d = ft_dicke, $fn = 24);
                translate(pt(i + 1)) circle(d = ft_dicke, $fn = 24);
            }
            // Wurzelblock an der Deckplatte
            translate([min(w[1], w[1] + s * 1), z0 - ft_dicke / 2])
                square([1, z_oben - platte_h / 2 - z0 + ft_dicke / 2]);
        }
        // Fenster mit 45°-Giebel, ohne Stützen druckbar
        a = w[0] + s * ft_fuss;
        b = w[1];
        h = abs(b - a) / 2;
        spitze = ft_links - ft_steg;
        translate([0, 0, -1]) linear_extrude(z_platte + ft_tasche + 1)
            polygon([[-ft_steg, a], [-(spitze - h), a], [-spitze, (a + b) / 2],
                     [-(spitze - h), b], [-ft_steg, b]]);
    }
}

// Rand links innen mit 45° statt überhängend
module ft_randkeil(x, y0, y1) {
    d = z_platte - z_tief;
    translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
        polygon([[x, z_tief], [x - rand_b, z_tief],
                 [x - rand_b, z_platte + 0.1], [x + d + 0.1, z_platte + 0.1]]);
}

module federtaste() {
    difference() {
        union() {
            difference() {
                ft_koerper();
                intersection() {
                    translate([0, 0, z_tief]) koerper_innen();
                    translate([-50, -5, z_tief - 1]) cube([60, 60, z_platte - z_tief + 1]);
                }
                // rechts kein Rand, dort laufen die Federn bis zum Druckbett
                translate([-4, rand_b + 0.6, z_tief - 1])
                    cube([5, t_ges - 2 * rand_b - 1.2, z_platte - z_tief + 1]);
                // Rand über der Mechanik kürzen
                translate([0, 0, z_tief - 1]) linear_extrude(z_rand - z_tief + 1) difference() {
                    translate([-50, -5]) square([60, 60]);
                    offset(delta = 0.25) offset(delta = -0.25) difference() {
                        umriss();
                        offset(delta = mech_luft) mechanik_2d();
                    }
                }
                // Taschen über den Federarmen
                for (w = [[ft_vorn[0] - 0.6, ft_vorn[1]], [ft_hinten[1], ft_hinten[0] + 0.6]])
                    translate([-ft_links - 0.3, w[0], z_platte - 0.5])
                        cube([ft_links + 1, w[1] - w[0], ft_tasche + 0.5]);
            }
            intersection() {
                ft_koerper();
                ft_randkeil(-b_unten + rand_b, rand_b, t_ges - t_oben);
            }
            // Stempel, nach rechts unten mit 45°-Anlauf
            hull() {
                translate([glocke_x, glocke_y, glocke_h - mulde_t])
                    cylinder(h = z_platte + 0.2 - glocke_h + mulde_t, d = stempel_d);
                translate([glocke_x + 1, glocke_y, z_platte])
                    cylinder(h = 0.2, d = stempel_d);
            }
            ft_arm(ft_vorn, 0);
            ft_arm(ft_hinten, mechanik_h);
        }
        translate([glocke_x, glocke_y, glocke_h - mulde_t - 1])
            cylinder(h = mulde_t + 1, d = mulde_d);
        if (symbol) translate([0, 0, z_oben - ft_symbol])
            linear_extrude(ft_symbol + 1) pfeil();
    }
}

if (teil == "federtaste")
    rotate([0, 90, 0]) federtaste();
else if (teil == "federansicht")
    federtaste();
else if (teil == "federn")
    federn_druck();
else if (teil == "taste")
    // Druckorientierung: Sichtseite auf dem Druckbett, keine Stützen
    translate([0, 0, z_oben]) rotate([180, 0, 0]) taste();
else if (teil == "schablone")
    schablone();
else {
    taste();
    color("tomato") for (x = feder_x)
        translate([x - federn[0][1] / 2, 0, z_oben - platte_h])
            rotate([90, 0, 90]) feder(federn[0]);
    %linear_extrude(mechanik_h) mechanik_2d();
    %translate([glocke_x, glocke_y, 0]) cylinder(h = glocke_h, d1 = 9, d2 = glocke_d);
}
