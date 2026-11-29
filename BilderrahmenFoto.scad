// Parametrischer Bilderrahmen (zweiteilig, Snap-Fit)
// Maße in mm

include <BOSL2/std.scad>

$fn = 36;

// === Parameter ===
foto_breite      = 155;
foto_hoehe       = 92;
papier_dicke     = 0.1;   // ~80g/m² Kopierpapier

rahmen_breite    = 8;     // Rahmenleiste ringsum
rahmen_tiefe     = 8;     // Gesamttiefe (beide Teile); min 8 für ausreichend Clip-Federweg

ausschnitt_tol_x = 2;    // Bildausschnitt je Seite nach innen (mm)
ausschnitt_tol_y = 2;
einlage_tol      = 0.3;  // Spielraum Fotonut

rundung_r        = 2;    // Außenkantenrundung

clip_breite      = 8;    // Federzungen-Breite (mm)
clip_dicke       = 0.8;  // Federzungen-Wandstärke (mm)
clip_haken       = 1.2;  // Hakentiefe (mm)
clip_tol         = 0.2;  // Spiel Haken ↔ Absatz

nagel_loch_d     = 5;    // Nagelkopf-Durchmesser
nagel_schlitz_b  = 2.5;  // Nagelschaft-Schlitzbreite
nagel_schlitz_l  = 10;   // Schlitzlänge (Hänge-Hub)
mit_nagelloch    = true; // false = ohne Nagelschlitz drucken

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

        // Snap-Absatz: äußere Stufe nahe Vorderseite
        translate([0, 0, teil_tiefe - clip_haken - clip_tol])
        linear_extrude(height = clip_haken + clip_tol + 0.1)
        difference() {
            square([aussen_b + 1,            aussen_h + 1],            center=true);
            square([aussen_b - 2*clip_haken, aussen_h - 2*clip_haken], center=true);
        }
    }
}

// Einzelne Federzunge (z=0 = Ansatzpunkt am Vorderteil-Rücken)
// Körper in +y, Haken in -y, Freies Ende bei z_max
module snap_clip() {
    arm = clip_haken + clip_tol;   // Armläge bis Haken-Eingriff

    union() {
        // Arm
        cube([clip_breite, clip_dicke, arm + clip_haken]);
        // Haken mit 45°-Einführungsschräge am freien Ende
        translate([0, -clip_haken, arm])
        hull() {
            cube([clip_breite, clip_haken, clip_haken]);
            translate([0, clip_haken - 0.01, clip_haken])
                cube([clip_breite, 0.01, 0.01]);
        }
    }
}

module vorderteil() {
    // Vorderseite (PEI, BOTTOM) gerundet; Rückseite (TOP, flach)
    rund = [BOTTOM+LEFT, BOTTOM+RIGHT, BOTTOM+BACK, BOTTOM+FWD,
            LEFT+BACK,   LEFT+FWD,    RIGHT+BACK,   RIGHT+FWD];

    ausschnitt_b = foto_breite - 2 * ausschnitt_tol_x;
    ausschnitt_h = foto_hoehe  - 2 * ausschnitt_tol_y;

    union() {
        difference() {
            cuboid([aussen_b, aussen_h, teil_tiefe],
                   rounding = rundung_r, edges = rund, anchor = BOTTOM);
            // Bildausschnitt (durchgehend)
            translate([-ausschnitt_b/2, -ausschnitt_h/2, -0.1])
                cube([ausschnitt_b, ausschnitt_h, teil_tiefe + 0.2]);
        }

        // Clips auf Längsseiten (y = ±aussen_h/2), je 2 pro Seite
        for (xi = [-aussen_b/4, aussen_b/4]) {
            // BACK-Seite (y = +aussen_h/2): Körper nach +y, Haken nach -y
            translate([xi - clip_breite/2, aussen_h/2, teil_tiefe])
                snap_clip();
            // FWD-Seite (y = -aussen_h/2): gespiegelt
            translate([xi - clip_breite/2, -aussen_h/2, teil_tiefe])
            mirror([0,1,0])
                snap_clip();
        }
    }
}


// ===== Render =====

if (show == "rueck" || show == "all")
    rueckteil();

if (show == "all") {
    // Vorderteil in Montageposition: umgedreht, Rücken auf Rücken
    translate([0, 0, 2 * teil_tiefe])
    rotate([180, 0, 0])
        color("lightgray", 0.85) vorderteil();
    // Foto einlegen
    translate([0, 0, teil_tiefe - papier_dicke])
        foto();
}

if (show == "vorder")
    vorderteil();
