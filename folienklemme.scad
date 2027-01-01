// Folienklemme: C-Klemme, hält eine dicke Folie, die um ein Holzbrett geschlagen ist.
// Gemessene Dicke Brett inkl. Folie: 36 mm.
// Druck: flach auf dem Profil liegend, ohne Stützen,
// mindestens 4 Wandlinien oder 100 % Infill.

/* [Material] */
// Druckmaterial (bestimmt die Wandstärke)
material = "PLA"; // ["PLA", "PETG"]
// Wandstärke bei PLA (mm)
t_pla = 5;
// Wandstärke bei PETG (mm)
t_petg = 6;

/* [Maße] */
// Innendurchmesser Bogen und Armlänge (mm)
x = 36;
// Vorspannung: Öffnung vorne = x - vorspannung (mm)
vorspannung = 3;
// Breite der Klemme = Extrusionshöhe (mm)
breite = 36;

/* [Qualität] */
// Auflösung der Rundungen
$fn = 128;

/* [Hidden] */
t = material == "PETG" ? t_petg : t_pla;

// Halbring hinten (90° bis 270°), Mittelpunkt im Ursprung
module bogen() {
    difference() {
        circle(r = x/2 + t);
        circle(r = x/2);
        // vordere Hälfte (+X) wegschneiden
        translate([0, -(x/2 + t + 1)])
            square([x/2 + t + 1, x + 2*t + 2]);
    }
}

// Arm, nach vorne um vorspannung/2 nach innen geneigt; seite = 1 oben, -1 unten
module arm(seite) {
    hull() {
        translate([0, seite * (x/2 + t/2)])
            circle(d = t);
        translate([x, seite * (x/2 + t/2 - vorspannung/2)])
            circle(d = t);
    }
}

module profil() {
    bogen();
    arm(1);
    arm(-1);
}

linear_extrude(breite)
    profil();
