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
ausschnitt_b_oben  = 25.6;  // (*) Breite des oberen, breiten Teils
ausschnitt_b_unten = 20.8;  // (*) Breite des unteren, schmalen Teils
ausschnitt_t       = 35.1;  // (*) Gesamttiefe über beide Reihen
ausschnitt_t_oben  = 16.0;  // (*) Tiefe des oberen, breiten Teils
spiel              = 0.3;   // Luft pro Seite, damit nichts klemmt

/* [Höhen] */
glocke_h   = 3.5;  // (*) Höhe der Gummiglocke über dem Tastaturblech
hub        = 2.0;  // (*) Tastenhub
taste_ueber_glocke = 2.0; // (*) Oberseite Taste über Oberkante Glocke
platte_h   = 1.2;  // Dicke der Deckplatte
boden_luft = 0.4;  // Restluft unter dem Rand bei voll gedrückter Taste

/* [Stempel auf der Gummiglocke] */
glocke_x  = -10.4; // (*) Mitte der Glocke ab rechter Tastenkante
glocke_y  = 17.3;  // (*) Mitte der Glocke ab unterer Tastenkante
stempel_d = 7.0;

/* [Form] */
ecke_r  = 1.5;  // Eckenradius
rand_b  = 1.2;  // Wandstärke des umlaufenden Randes
fase    = 0.4;  // Fase an der Oberkante
symbol  = true; // Enter-Pfeil eingraviert
symbol_tiefe = 0.4;

b_oben  = ausschnitt_b_oben  - 2 * spiel;
b_unten = ausschnitt_b_unten - 2 * spiel;
t_ges   = ausschnitt_t       - 2 * spiel;
t_oben  = ausschnitt_t_oben  - 2 * spiel;

z_oben = glocke_h + taste_ueber_glocke; // Oberseite in Ruhelage über Blech
z_rand = hub + boden_luft;              // Unterkante Rand in Ruhelage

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

// Flache Passprobe: Umriss plus Loch an der angenommenen Glockenmitte
module schablone() {
    linear_extrude(0.8) difference() {
        umriss();
        translate([glocke_x, glocke_y]) circle(d = stempel_d);
    }
}

if (teil == "taste")
    // Druckorientierung: Sichtseite auf dem Druckbett, keine Stützen
    translate([0, 0, z_oben]) rotate([180, 0, 0]) taste();
else if (teil == "schablone")
    schablone();
else {
    taste();
    %translate([glocke_x, glocke_y, 0]) cylinder(h = glocke_h, d1 = 9, d2 = 5);
}
