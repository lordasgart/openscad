// Parametrischer Bilderrahmen (zweiteilig, Snap-Lip)
// Maße in mm

include <BOSL2/std.scad>

$fn = 36;

// === Parameter ===
foto_breite      = 155;
foto_hoehe       = 92;
papier_dicke     = 0.1;   // ~80g/m² Kopierpapier

rahmen_breite    = 8;     // Rahmenleiste ringsum
rahmen_tiefe     = 8;     // Gesamttiefe (beide Teile zusammen)

ausschnitt_tol_x = 2;    // Bildausschnitt je Seite nach innen (mm)
ausschnitt_tol_y = 2;
einlage_tol      = 0.3;  // Spielraum Fotonut

rundung_r        = 3;    // Außenkantenrundung (großzügiger)

// Snap-Lip
lip_thick  = 1.2;   // Lippendicke (radial)
lip_h      = 3.0;   // Lippenhöhe (wie weit über den Rückteil)
lip_tol    = 0.3;   // Spiel zwischen Lippe und Rückteil
snap_depth = 0.3;   // 45°-Fase am Lippenende

nagel_loch_d     = 5;
nagel_schlitz_b  = 2.5;
nagel_schlitz_l  = 10;
mit_nagelloch    = false;

// Materialspar-Kanäle auf der Rückseite (Fotoauflage bleibt geschlossen).
// Querschnitt: Trapez mit 45°-Flanken und kurzem flachem Dach (Brücke).
// Ungerade Anzahl: mittlerer Kanal liegt zentral -> Aufhängung an Nagel.
// Gerade Anzahl:   in der Mitte liegt ein Steg  -> Klebeband/Klebepad.
mit_kanaelen     = true;
kanal_anzahl     = 5;
kanal_breite     = 12;    // Breite unten (Öffnung auf der Rückseite)
kanal_decke      = 1.2;   // Restmaterial zwischen Kanaldach und Fotoauflage
kanal_rand       = rahmen_breite;  // Abstand der Kanäle zum Außenrand

// === Abgeleitete Größen ===
aussen_b   = foto_breite + 2 * rahmen_breite;  // 171 mm (Rückteil Außenmaß)
aussen_h   = foto_hoehe  + 2 * rahmen_breite;  // 108 mm
teil_tiefe = rahmen_tiefe / 2;                  //   4 mm

// Vorderteil Außenmaß = Rückteil + Lippe (bündig, kein Überhang)
vorder_b   = aussen_b + 2 * (lip_tol + lip_thick);  // 174.0 mm
vorder_h   = aussen_h + 2 * (lip_tol + lip_thick);  // 111.0 mm

// === Anzeige: "rueck" | "vorder" | "all" ===
show = "all";


// ===== Module =====

module foto() {
    color("white")
    translate([-(foto_breite/2), -(foto_hoehe/2), 0])
        cube([foto_breite, foto_hoehe, papier_dicke]);
}

module nagel_aussparung() {
    tiefe   = teil_tiefe * 0.75;
    y_mitte = aussen_h / 2 - rahmen_breite / 2 - 3;
    translate([0, y_mitte, 0]) {
        cylinder(d = nagel_loch_d, h = tiefe);
        translate([-nagel_schlitz_b/2, -nagel_schlitz_l, 0])
            cube([nagel_schlitz_b, nagel_schlitz_l, tiefe]);
    }
}

module rueckteil() {
    rund = [BOTTOM+LEFT, BOTTOM+RIGHT, BOTTOM+BACK, BOTTOM+FWD,
            LEFT+BACK,   LEFT+FWD,    RIGHT+BACK,   RIGHT+FWD];

    difference() {
        cuboid([aussen_b, aussen_h, teil_tiefe],
               rounding = rundung_r, edges = rund, anchor = BOTTOM);

        // Fotonut (von Vorderseite, zentriert)
        translate([-(foto_breite + einlage_tol) / 2,
                   -(foto_hoehe  + einlage_tol) / 2,
                   teil_tiefe - papier_dicke - einlage_tol])
            cube([foto_breite + einlage_tol,
                  foto_hoehe  + einlage_tol,
                  papier_dicke + einlage_tol + 0.1]);

        if (mit_nagelloch) nagel_aussparung();
        if (mit_kanaelen) kanaele();
    }
}

module kanaele() {
    foto_boden = teil_tiefe - papier_dicke - einlage_tol;  // Höhe der Fotoauflage
    k_tiefe    = foto_boden - kanal_decke;
    dach       = kanal_breite - 2 * k_tiefe;               // flache Brücke oben
    assert(dach >= 0, "kanal_breite zu klein für 45°-Flanken");

    feld_b = aussen_b - 2 * kanal_rand;
    feld_h = aussen_h - 2 * kanal_rand;
    teilung = feld_h / kanal_anzahl;

    for (j = [0 : kanal_anzahl - 1])
        translate([0, -feld_h/2 + teilung/2 + j * teilung, 0])
        hull() {
            translate([0, 0, -0.1])
                cuboid([feld_b, kanal_breite, 0.1], anchor = BOTTOM);
            translate([0, 0, k_tiefe - 0.01])
                cuboid([feld_b - 2 * k_tiefe, dach, 0.01], anchor = BOTTOM);
        }
}

// Snap-Lip: Lippe an der Rückseite des Vorderteils.
// Außenmaß = vorder_b (bündig mit Rahmenkörper = kein Überhang).
// Innenmaß mit Spiel über Rückteil, 45°-Fase am freien Ende.
module snap_lip() {
    ib_base = aussen_b + 2 * lip_tol;   // Innenmaß mit Spiel
    ih_base = aussen_h + 2 * lip_tol;
    ib_tip  = aussen_b;                  // Innenmaß am Ende (Snap, kein Spiel)
    ih_tip  = aussen_h;

    // Gerundete Außenkanten der Lippe (1mm)
    lip_r = 1.0;
    rund_lip = [BOTTOM+LEFT, BOTTOM+RIGHT, BOTTOM+BACK, BOTTOM+FWD,
                LEFT+BACK,   LEFT+FWD,    RIGHT+BACK,   RIGHT+FWD];

    difference() {
        cuboid([vorder_b, vorder_h, lip_h],
               rounding = lip_r, edges = rund_lip, anchor = BOTTOM);

        // Innenausschnitt: Spiel-Bereich
        translate([0, 0, -0.1])
        cuboid([ib_base, ih_base, lip_h - snap_depth + 0.1], anchor = BOTTOM);

        // 45°-Fase am freien Ende (Einführungsschräge + Snap)
        translate([0, 0, lip_h - snap_depth])
        hull() {
            cuboid([ib_base, ih_base, 0.01], anchor = BOTTOM);
            translate([0, 0, snap_depth])
            cuboid([ib_tip, ih_tip, 0.01], anchor = BOTTOM);
        }
    }
}

module vorderteil() {
    // Rahmenkörper: Außenmaß = vorder_b (bündig mit Lippe)
    rund = [BOTTOM+LEFT, BOTTOM+RIGHT, BOTTOM+BACK, BOTTOM+FWD,
            LEFT+BACK,   LEFT+FWD,    RIGHT+BACK,   RIGHT+FWD];

    ausschnitt_b = foto_breite - 2 * ausschnitt_tol_x;
    ausschnitt_h = foto_hoehe  - 2 * ausschnitt_tol_y;
    fase         = 1.0;   // Fase an Bildausschnitt-Innenkante

    union() {
        difference() {
            cuboid([vorder_b, vorder_h, teil_tiefe],
                   rounding = rundung_r, edges = rund, anchor = BOTTOM);

            // Bildausschnitt (durchgehend)
            translate([-ausschnitt_b/2, -ausschnitt_h/2, -0.1])
                cube([ausschnitt_b, ausschnitt_h, teil_tiefe + 0.2]);

            // 45°-Fase an der Innenkante des Bildausschnitts (Vorderseite)
            translate([0, 0, 0])
            hull() {
                cuboid([ausschnitt_b,        ausschnitt_h,        0.01], anchor = BOTTOM);
                cuboid([ausschnitt_b - fase*2, ausschnitt_h - fase*2, fase + 0.01], anchor = BOTTOM);
            }
        }

        // Snap-Lip an Rückseite
        translate([0, 0, teil_tiefe])
            snap_lip();
    }
}


// ===== Render =====

if (show == "rueck" || show == "all")
    rueckteil();

if (show == "all") {
    translate([0, 0, 2 * teil_tiefe])
    rotate([180, 0, 0])
        color("lightgray", 0.85) vorderteil();
    translate([0, 0, teil_tiefe - papier_dicke])
        foto();
}

if (show == "vorder")
    vorderteil();
