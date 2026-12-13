// KabelkugelDeathStar – Kabelkugel auf Basis der Thingiverse-Todesstern-
// Hälften (hohl). Die beiden STL-Hälften (oben/unten) werden zu einer Kugel
// vereint und – wie bei Kabelkugel.scad – in der XZ-Ebene (y=0) in vorne
// und hinten geteilt. So liegen alle 3 Kabeldurchführungen (links, rechts,
// unten) genau zur Hälfte in jeder Hälfte -> dort verkleben.
// Benötigt OpenSCAD 2026 mit Manifold-Backend (CGAL scheitert an der STL).

stl_dir = "/home/lordasgart/Nextcloud/Documents/3D/STL/Thingiverse/DeathStar/";

// Durchmesser Kabel / Loch
d2 = 8.5;
// Auflösung der Löcher (rund)
loch_fn = 96;

// "druck" = beide Hälften druckfertig nebeneinander
// "vorne" / "hinten" = einzelne Hälfte druckfertig
// "zusammen" = zusammengebaute Ansicht
teil = "druck";

// Drehung des Todessterns um die Hochachse: verschiebt den Superlaser-
// Krater von der Mitte der hinteren Hälfte Richtung Loch rechts (+X).
// 0 = mittig. Bis ~60 bleibt der Krater in der hinteren Hälfte und frei
// vom Loch.
krater_winkel = 45;

// Außenradius der STL-Hälften (oben ~35, unten ~34.6), mit Reserve
ra = 36;

// Beide STLs liegen mit der Schnittfläche auf z=0, Kuppel nach +Z, Zentrum
// im Ursprung. Die untere wird an z=0 gespiegelt. Der Superlaser-Krater
// liegt danach in der hinteren Hälfte (-Y), gedreht um krater_winkel.
// DeathStarTop_Hollow_clean.stl = Original ohne 23 entartete Mini-Körper
// (Volumen ~0, einer invertiert) im Krater, die den Slicer stören.
// Die Hälften überlappen minimal, damit sie zu EINEM Körper verschmelzen
// (bloß berührende Flächen bleiben getrennte Körper).
ueberlappung = 0.01;
module todesstern() rotate([0, 0, krater_winkel]) {
    translate([0, 0, -ueberlappung])
        import(str(stl_dir, "DeathStarTop_Hollow_clean.stl"), convexity = 10);
    mirror([0, 0, 1])
        import(str(stl_dir, "DeathStarBottom_Hollow.STL"), convexity = 10);
}

module kugel() {
    difference() {
        todesstern();

        // links + rechts (durchgehend entlang X)
        rotate([0, 90, 0])
            cylinder(h = 2 * ra + 2, d = d2, center = true, $fn = loch_fn);
        // unten (entlang -Z)
        translate([0, 0, -ra - 1])
            cylinder(h = ra + 1, d = d2, $fn = loch_fn);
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

abstand = ra + 3;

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
