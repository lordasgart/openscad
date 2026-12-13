// Blende für Kordelloch im Schneidbrett
// Deckel füllt die Fräsung (bis 20,25 mm / 1,8 mm tief),
// Lamellenstopfen mit Kreuzschlitz klemmt im 8,4-mm-Loch (mit Kordelresten).
// Ohne Kleber: einschlagen (Holzklotz auflegen).
//
// Modelliert in Druckorientierung: Sichtseite liegt auf dem Druckbett (z=0),
// Stopfen zeigt nach oben. Keine Stützen nötig (Greifflanken 45°).

$fn = 96;

/* [Deckel / Fräsung] */
deckel_d_sicht = 20.2;  // Durchmesser an der Sichtseite (Fräsung: bis 20,25)
deckel_d_unten = 19.9;  // Durchmesser zur Fräsungssohle -> leicht konisch, klemmt am Rand
deckel_h       = 1.7;   // Fräsung 1,8 -> Deckel 0,1 mm versenkt
deckel_fase    = 0.3;   // Fase an der Sichtkante

/* [Stopfen] */
stopfen_l      = 4.5;   // halbe Lochtiefe reicht, Deckel liegt auf
kern_d         = 7.0;   // Platz für Kordelreste
lamelle_d      = 8.9;   // Loch 8,4 -> 0,25 mm Übermaß pro Seite
lamelle_rampe  = 1.7;   // flache Auflaufschräge Richtung Spitze
lamellen       = 1;
hals_h         = 0.6;   // glattes Stück unter dem Deckel
spitze_h       = 1.2;
spitze_d       = 5.6;

/* [Federung] */
schlitze       = 2;     // 2 = Kreuzschlitz (4 Segmente)
schlitz_b      = 1.4;
schlitz_start  = 1.0;   // Abstand Schlitzbeginn ab Deckelunterseite
bohrung_d      = 2.4;   // Mittelbohrung macht die Segmente federnder

kern_r    = kern_d / 2;
lam_r     = lamelle_d / 2;
flanke    = lam_r - kern_r;          // 45°-Greifflanke (druckbar)
teilung   = flanke + lamelle_rampe;
z_top     = deckel_h + stopfen_l;

assert(hals_h + lamellen * teilung + spitze_h <= stopfen_l,
       "Lamellen passen nicht auf die Stopfenlänge");

function lamellen_punkte() = [
    for (i = [0 : lamellen - 1])
        let (z0 = deckel_h + hals_h + i * teilung)
        each [[lam_r, z0 + flanke], [kern_r, z0 + teilung]]
];

profil = concat(
    [[0, 0],
     [deckel_d_sicht / 2 - deckel_fase, 0],
     [deckel_d_sicht / 2, deckel_fase],
     [deckel_d_unten / 2, deckel_h],
     [kern_r, deckel_h],
     [kern_r, deckel_h + hals_h]],
    lamellen_punkte(),
    [[kern_r, z_top - spitze_h],
     [spitze_d / 2, z_top],
     [0, z_top]]
);

difference() {
    rotate_extrude() polygon(profil);

    // Schlitze von der Spitze bis kurz unter den Deckel
    for (i = [0 : schlitze - 1])
        rotate([0, 0, i * 180 / schlitze])
            translate([-(lamelle_d + 2) / 2, -schlitz_b / 2, deckel_h + schlitz_start])
                cube([lamelle_d + 2, schlitz_b, stopfen_l]);

    // Mittelbohrung (nicht durch die Sichtseite)
    translate([0, 0, deckel_h + 0.5])
        cylinder(h = stopfen_l, d = bohrung_d);
}
