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

rundung_r        = 2;    // Außenkantenrundung

// Snap-Lip (Vorderteil umgreift Rückteil von außen)
lip_thick  = 1.2;   // Lippendicke (radial)
lip_h      = 3.0;   // Lippenhöhe (wie weit sie über den Rückteil greift)
lip_tol    = 0.3;   // Spiel zwischen Lippe innen und Rückteil außen
snap_depth = 0.3;   // 45°-Fase am Lippenende (Einführungsschräge + Snap)

nagel_loch_d     = 5;    // Nagelkopf-Durchmesser
nagel_schlitz_b  = 2.5;  // Nagelschaft-Schlitzbreite
nagel_schlitz_l  = 10;   // Schlitzlänge (Hänge-Hub)
mit_nagelloch    = false;

// === Abgeleitete Größen ===
aussen_b   = foto_breite + 2 * rahmen_breite;  // 171 mm
aussen_h   = foto_hoehe  + 2 * rahmen_breite;  // 108 mm
teil_tiefe = rahmen_tiefe / 2;                  //   4 mm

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
    }
}

// Snap-Lip: rechteckige Lippe, greift außen über den Rückteil.
// z=0: Ansatz an der Rückseite des Vorderteils; z=lip_h: freies Ende (Einführungsende).
// 45°-Fase am freien Ende = supportfrei druckbar.
module snap_lip() {
    ob = aussen_b + 2 * (lip_tol + lip_thick);  // Lippe Außenmaß
    oh = aussen_h + 2 * (lip_tol + lip_thick);
    ib_base = aussen_b + 2 * lip_tol;            // Innenmaß mit Spiel (Hauptbereich)
    ih_base = aussen_h + 2 * lip_tol;
    ib_tip  = aussen_b;                           // Innenmaß am Lippenende (Fase = kein Spiel)
    ih_tip  = aussen_h;

    difference() {
        // Lippenkörper
        cuboid([ob, oh, lip_h], anchor = BOTTOM);

        // Innenausschnitt: Spiel über die meiste Höhe
        translate([0, 0, -0.1])
        cuboid([ib_base, ih_base, lip_h - snap_depth + 0.1], anchor = BOTTOM);

        // 45°-Fase am freien Ende: Innenmaß verjüngt von ib_base auf ib_tip
        translate([0, 0, lip_h - snap_depth])
        hull() {
            cuboid([ib_base, ih_base, 0.01], anchor = BOTTOM);
            translate([0, 0, snap_depth])
            cuboid([ib_tip,  ih_tip,  0.01], anchor = BOTTOM);
        }
    }
}

module vorderteil() {
    rund = [BOTTOM+LEFT, BOTTOM+RIGHT, BOTTOM+BACK, BOTTOM+FWD,
            LEFT+BACK,   LEFT+FWD,    RIGHT+BACK,   RIGHT+FWD];

    ausschnitt_b = foto_breite - 2 * ausschnitt_tol_x;
    ausschnitt_h = foto_hoehe  - 2 * ausschnitt_tol_y;

    union() {
        // Rahmenkörper
        difference() {
            cuboid([aussen_b, aussen_h, teil_tiefe],
                   rounding = rundung_r, edges = rund, anchor = BOTTOM);
            translate([-ausschnitt_b/2, -ausschnitt_h/2, -0.1])
                cube([ausschnitt_b, ausschnitt_h, teil_tiefe + 0.2]);
        }

        // Snap-Lip an der Rückseite (z=teil_tiefe), zentriert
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
