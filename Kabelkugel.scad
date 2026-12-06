// Kabelkugel – polygonale Hohlkugel mit 3 runden Kabeldurchführungen
// (links, rechts, unten). Geteilt in der XZ-Ebene (y=0), sodass jedes
// Loch genau zur Hälfte in jeder Kugelhälfte liegt -> dort verkleben.

// Innendurchmesser Kugel
d1 = 68;
// Durchmesser Kabel / Loch
d2 = 8.4;
// Wandstärke
wand = 2;
// Polygon-Auflösung der Kugel (klein = kantiger, durch 4 teilbar halten)
kugel_fn = 24;
// Auflösung der Löcher (rund)
loch_fn = 96;

// "druck" = beide Hälften druckfertig nebeneinander
// "vorne" / "hinten" = einzelne Hälfte druckfertig
// "zusammen" = zusammengebaute Ansicht
teil = "druck";

// Polygonflächen liegen innerhalb des Eckpunktradius -> so vergrößern,
// dass die Flächen (nicht nur die Ecken) den Innendurchmesser d1 einhalten.
k = 1 / cos(180 / kugel_fn);
ri = d1 / 2;
ra = ri + wand;

module kugel() {
    difference() {
        sphere(r = ra * k, $fn = kugel_fn);
        sphere(r = ri * k, $fn = kugel_fn);

        // links + rechts (durchgehend entlang X)
        rotate([0, 90, 0])
            cylinder(h = 2 * ra * k + 2, d = d2, center = true, $fn = loch_fn);
        // unten (entlang -Z)
        translate([0, 0, -ra * k - 1])
            cylinder(h = ra * k + 1, d = d2, $fn = loch_fn);
    }
}

// Hälfte y >= 0 (s = 1) bzw. y <= 0 (s = -1)
module haelfte(s) {
    intersection() {
        kugel();
        translate([-ra * 2, s > 0 ? 0 : -ra * 2, -ra * 2])
            cube([ra * 4, ra * 2, ra * 4]);
    }
}

// Schnittfläche auf das Druckbett legen
module druck_vorne()  rotate([ 90, 0, 0]) haelfte(1);
module druck_hinten() rotate([-90, 0, 0]) haelfte(-1);

abstand = ra * k + 5;

if (teil == "zusammen") {
    kugel();
} else if (teil == "vorne") {
    druck_vorne();
} else if (teil == "hinten") {
    druck_hinten();
} else {
    translate([-abstand, 0, 0]) druck_vorne();
    translate([ abstand, 0, 0]) druck_hinten();
}
