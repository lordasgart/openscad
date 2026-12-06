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
// Nase mit gestuftem Klemmschlitz außen am Boden (Kabel läuft quer
// durch die Breite b, entlang der Spiegelkante):
//
//      \    /      <- Einführschräge
//       |  |       <- gerader Teil: 1,8-mm-Kabel (Weihnachtskette),
//       |  |          beide Adern hintereinander, leicht geklemmt
//        \/        <- V: dünner Draht (Osterkette) ganz unten
//     ________
//    | Clip   |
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

// --- Nase mit Klemmschlitz ---
// Kabeldurchmesser einer Ader (Weihnachtskette)
cable_d = 1.8;
// Anzahl Adern hintereinander im geraden Teil
cable_n = 2;
// Breite des geraden Schlitzteils (kleiner als cable_d = Klemmung)
slot_w = 1.5;
// Öffnung oben an der Einführschräge
slot_lead_w = 3.2;
// Tiefe der Einführschräge
slot_lead = 1;
// Tiefe des V-Teils für den dünnen Draht
v_d = 2;
// Engste Stelle unten im V
v_min = 0.2;
// Wandstärke links/rechts vom Schlitz
nose_wall = 2.5;
// Material zwischen V-Spitze und Clipboden
nose_floor = 0.4;
// Hohlkehle zwischen Nase und Clip
f = 1;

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

slot_straight = cable_n * cable_d;
hn = slot_lead + slot_straight + v_d + nose_floor;  // Höhe der Nase
nose_x = slot_w + 2 * nose_wall;                    // Breite der Nase
cx = total_x / 2;

module nose_outer2d() {
    // reicht bis y = r in den Clip hinein, damit die Rundung verdeckt ist
    translate([cx - nose_x/2, -hn])
        offset(r = r) offset(delta = -r)
            square([nose_x, hn + r]);
}

module slot2d() {
    y_lead = -hn + slot_lead;
    y_str  = y_lead + slot_straight;
    y_v    = y_str + v_d;
    polygon([
        [cx - slot_lead_w/2, -hn - 1],
        [cx + slot_lead_w/2, -hn - 1],
        [cx + slot_lead_w/2, -hn],
        [cx + slot_w/2,      y_lead],
        [cx + slot_w/2,      y_str],
        [cx + v_min/2,       y_v],
        [cx - v_min/2,       y_v],
        [cx - slot_w/2,      y_str],
        [cx - slot_w/2,      y_lead],
        [cx - slot_lead_w/2, -hn]
    ]);
}

module clip2d() {
    union() {
        difference() {
            // Hohlkehle nur an der Außenkontur (Schlitz bleibt scharf)
            offset(r = -f) offset(delta = f)
                union() {
                    outer2d();
                    nose_outer2d();
                }
            gap2d();
            slot2d();
        }
        ribs2d();
    }
}

linear_extrude(height = b)
    clip2d();

// Spiegel zur Kontrolle (nur Vorschau)
%translate([w, w, -5]) cube([tm, d + 10, b + 10]);
