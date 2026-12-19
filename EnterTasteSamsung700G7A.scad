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
teil = "taste"; // [taste, schablone, ansicht]

/* [Ausschnitt im Gehäuse] */
ausschnitt_b_oben  = 25.0;  // "+"-Taste bis Rand (Schablone 1 mit 25,0 passte ohne Spiel)
ausschnitt_b_unten = 20.2;  // "#"-Taste bis Rand (Schablone 1 mit 20,2 ging gerade so rein)
ausschnitt_t       = 38.5;  // Backspace bis Shift, gemessen
ausschnitt_t_oben  = 19.5;  // (*) Backspace bis Oberkante "#"-Taste
spiel              = 0.8;   // Spalt pro Seite (Schablone 2: 0,8 mm einseitig sah richtig aus)

/* [Höhen] */
mechanik_h = 0.7;  // zusammengeklappte Plastikmechanik auf dem Blech, gemessen
glocke_h   = mechanik_h + 3.0; // Oberkante Gummiglocke über dem Blech, gemessen
glocke_d   = 3.6;  // Durchmesser der Glocke oben, gemessen
hub        = 3.0;  // Tastenhub, gemessen (5,5 -> 2,5 mm)
taste_ueber_glocke = 1.76; // Oberseite bei 5,46 mm (Nachbartasten 5,5), Raster 0,2 + n * 0,12
platte_h   = 1.16; // Dicke der Deckplatte (0,2 + 8 * 0,12)
boden_luft = 0.36; // Restluft zwischen Rand und Mechanik bei voll gedrückter Taste

/* [Stempel auf der Gummiglocke] */
glocke_re = 11.5;  // Mitte der Glocke ab rechtem Rand des Ausschnitts (Schablone 2)
glocke_un = 18.9;  // Mitte der Glocke ab Shift-Taste (Schablone 2)
stempel_d = 7.0;

/* [Schablone] */
schablone_h = 0.8;
griff_b     = 12;   // Griffsteg zum Herausziehen
griff_d     = 2.4;
griff_h     = 10;   // über der Platte
griff_y     = 6;    // Mitte ab unterer Tastenkante, frei vom Fadenkreuz

/* [Form] */
ecke_r  = 1.5;  // Eckenradius
rand_b  = 1.2;  // Wandstärke des umlaufenden Randes
fase    = 0.44; // Fase an der Oberkante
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
z_rand = mechanik_h + hub + boden_luft; // Unterkante Rand in Ruhelage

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

// Gebrauchslage, z = 0 ist das Tastaturblech
module taste() {
    stufen = 4;
    difference() {
        union() {
            // Deckplatte mit Rand
            difference() {
                translate([0, 0, z_rand])
                    linear_extrude(z_oben - fase - z_rand) umriss();
                translate([0, 0, z_rand - 1])
                    linear_extrude(z_oben - platte_h - z_rand + 1)
                        offset(delta = -rand_b) umriss();
            }
            // Fase in Schichthöhen-Stufen
            for (i = [0 : stufen - 1])
                translate([0, 0, z_oben - fase + i * fase / stufen - 0.01])
                    linear_extrude(fase / stufen + 0.01)
                        offset(delta = -(i + 1) * fase / stufen) umriss();
            // Stempel
            translate([glocke_x, glocke_y, glocke_h])
                cylinder(h = z_oben - platte_h / 2 - glocke_h, d = stempel_d);
        }
        if (symbol)
            translate([0, 0, z_oben - symbol_tiefe])
                linear_extrude(symbol_tiefe + 1) pfeil();
    }
}

// Passprobe: Umriss, Loch an der angenommenen Glockenmitte und Griff
module schablone() {
    linear_extrude(schablone_h) difference() {
        umriss();
        translate([glocke_x, glocke_y]) {
            circle(d = stempel_d);
            // Fadenkreuz: Versatz zur Glocke direkt ablesbar
            square([stempel_d + 5, 0.8], center = true);
            square([0.8, stempel_d + 5], center = true);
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

if (teil == "taste")
    // Druckorientierung: Sichtseite auf dem Druckbett, keine Stützen
    translate([0, 0, z_oben]) rotate([180, 0, 0]) taste();
else if (teil == "schablone")
    schablone();
else {
    taste();
    %translate([glocke_x, glocke_y, 0]) cylinder(h = glocke_h, d1 = 9, d2 = glocke_d);
}
