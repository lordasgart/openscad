// MoonCity – "Moon city" (Thingiverse 2245289, kijai) ohne Standfuß:
// unten rund (Kugelform fortgesetzt, Hohlraum gefüllt) und oben optional
// mit Öse zum Aufhängen.
// Benötigt OpenSCAD 2026 mit Manifold-Backend.
// Lizenz des Originals: CC BY-NC-ND -> nur privat, Bearbeitung nicht teilen.

stl = "/home/lordasgart/Nextcloud/Documents/3D/STL/Thingiverse/Moon city - 2245289/files/moon_city_final.stl";

// Öse zum Aufhängen
oese = true;
// Innendurchmesser der Öse
oese_d = 8;
// Materialstärke der Öse
oese_s = 5;
// Drehung der Öse um die Hochachse (0 = Loch zeigt nach vorne)
oese_winkel = 0;
// Y-Position der Öse: über dem Schwerpunkt, damit der Mond gerade hängt
oese_y = 27.5;

// Mondstruktur auf der Unterseite (false = glatte Kugel)
struktur = true;

/* [Hidden] */
// Mondkugel, aus der STL-Außenfläche eingepasst (Abweichung ~0.5 mm)
kugel_m = [-0.17, 5.13, 73.16];
kugel_r = 72.45;
// Bereich, in dem Standfuß und Auslauf liegen (nach hinten versetzt, damit
// der Krater rechts daneben unversehrt bleibt)
fuss_m = [-4, 18.7];
fuss_r = 35;
fuss_h = 23;
// Struktur unten = geklontes Stück der echten Mondoberfläche (obere
// Rückseite mit kleinem Krater). Drehung um die Kugelmitte so gewählt,
// dass die Ränder möglichst gut zur Umgebung passen.
klon_drehung = [-117.6, -9.4, 317.1];
// Dicke des geklonten Stücks (tiefer als der Krater)
klon_t = struktur ? 4 : 0;
// Überstand der Struktur unter die Kugelform, damit der Mond auf z=0 steht
klon_unten = 1.052;

module mond() import(stl, convexity = 10);
// t = Abstand unter der Mondoberfläche
module mondkugel(t = 0) translate(kugel_m) sphere(r = kugel_r - t, $fn = 360);
module fussbereich(plus = 0) translate([fuss_m.x, fuss_m.y, -5])
    cylinder(r = fuss_r + plus, h = fuss_h + 5, $fn = 180);

module klon() intersection() {
    difference() {
        translate(kugel_m) rotate(klon_drehung) translate(-kugel_m) mond();
        // minimal tiefer, damit Klon und Kern verschmelzen
        mondkugel(klon_t + 0.2);
    }
    fussbereich(0.2);
}

// Alles im Fußbereich außerhalb der Kugelform (bzw. Platz für den Klon)
module standfuss() difference() {
    fussbereich();
    mondkugel(klon_t);
}

// Füllt den Hohlraum. Das Profil [Radius, Höhe] liegt überall zwischen der
// Hohlraumdecke und dem Stadtboden darüber (an der STL ausgemessen).
module fuellung() intersection() {
    mondkugel(klon_t);
    translate([0, 17, 0]) rotate_extrude($fn = 180)
        polygon([[0, -5], [36, -5], [36, 10], [24, 16.5], [16, 21.2],
                 [12, 23.8], [6, 26], [0, 26.5]]);
}

// Kugeloberfläche oben an der Stelle oese_y
oese_z = kugel_m.z + sqrt(pow(kugel_r, 2) - pow(oese_y - kugel_m.y, 2));

module aufhaengung() {
    rm = (oese_d + oese_s) / 2;
    translate([0, oese_y, oese_z + oese_d / 2 - 0.5]) rotate([90, 0, oese_winkel])
        rotate_extrude($fn = 96) translate([rm, 0]) circle(d = oese_s, $fn = 48);
}

// Tiefster Punkt der Kugel auf z=0
translate([0, 0, kugel_r - kugel_m.z + (struktur ? klon_unten : 0)]) {
    difference() {
        mond();
        standfuss();
    }
    fuellung();
    if (struktur) klon();
    if (oese) aufhaengung();
}
