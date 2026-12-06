// Spiegelclip.scad
// Clip zum Aufstecken auf einen Spiegel (z.B. für Lichterketten).
// Erstmal nur der Clip-Anteil.
//
// Variante: Quetschrippen (für PLA unter Last)
// Der Spalt ist etwas weiter als der Spiegel, d.h. die Arme stehen kaum
// unter Dauerspannung (PLA kriecht sonst). Die Klemmung kommt von kleinen
// Rippen am hinteren Arm, die sich beim ersten Aufstecken leicht
// verformen und Drucktoleranzen ausgleichen.
//
// Profil (Blick von der Seite), Spiegel steckt von oben rein:
//
//      vorne  hinten
//       |  |  \  |      <- Einführschräge
//       |  |  )  |      <- Rippe
//       |  |  )  |      <- Rippe
//       |  |  )  |      <- Rippe
//       |__|_____|
//
// Vorderseite (Glas) bleibt plan, Rippen nur hinten.
//
// Druckhinweis: so wie modelliert drucken (Profil liegt auf dem Druckbett,
// Breite b in Z). Rippen laufen dann quer zur Steckrichtung über die
// ganze Breite.

$fn = 36;

// Spiegeldicke
tm = 4.95;
// Spiel zwischen Spiegel und Arm (ohne Rippen)
clearance = 0.3;
// Überdeckung: um so viel ist der Spalt an den Rippen enger als der Spiegel
squeeze = 0.3;
// Wandstärke der Arme / des Bodens (dick = steif, Rippen nehmen die Toleranz)
w = 3;
// Armlänge (wie weit der Clip über den Spiegel greift)
d = 12;
// Breite des Clips (Testversion: 5)
b = 5;
// Anzahl Rippen
ribs = 3;
// Radius der Rippenrundung
rib_r = 0.8;
// Länge der Einführschräge oben
lead = 2;
// Öffnung oben an der Einführschräge
g_lead = tm + 1.5;
// Rundung der Außenkanten
r = 1;
// Rundung der inneren Ecken am Boden (Bruchschutz)
ri = 0.6;

g   = tm + clearance;          // Spalt ohne Rippen
p   = clearance + squeeze;     // wie weit eine Rippe in den Spalt ragt

total_x = 2*w + g;
total_y = w + d;

module outer2d() {
    // offset(-r) dann offset(+r): Außenmaße bleiben exakt erhalten
    offset(r = r) offset(delta = -r)
        square([total_x, total_y]);
}

module gap2d() {
    // Innenecken am Boden gerundet, Maße bleiben erhalten
    offset(r = ri) offset(delta = -ri)
    polygon([
        [w,          w],
        [w + g,      w],
        [w + g,      w + d - lead],
        [w + g_lead, total_y + 1],
        [w,          total_y + 1]
    ]);
}

// Rippen gleichmäßig zwischen Boden und Einführschräge verteilt
module ribs2d() {
    y0 = w + 1.5;
    y1 = w + d - lead - rib_r;
    for (i = [0 : ribs - 1])
        translate([w + g + rib_r - p,
                   ribs > 1 ? y0 + i * (y1 - y0) / (ribs - 1) : (y0 + y1) / 2])
            circle(r = rib_r);
}

module clip2d() {
    union() {
        difference() {
            outer2d();
            gap2d();
        }
        ribs2d();
    }
}

linear_extrude(height = b)
    clip2d();

// Spiegel zur Kontrolle (nur Vorschau)
%translate([w, w, -5]) cube([tm, d + 10, b + 10]);
