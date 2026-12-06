// Regalclip.scad
// Clip zum Aufstecken auf ein Regalbrett, mit flacher Platte für eine
// Krokodilklemme (z.B. Kerze einer alten 230-V-Weihnachtsbaumbeleuchtung).
// Grundprinzip wie Spiegelclip.scad: U-Profil mit Quetschrippen (PLA).
//
// Zwei Varianten (variant):
//   "horizontal": Platte liegt parallel zur Brettoberfläche
//   "vertikal":   Platte steht hochkant
//
// Platte: Querrillen für die Zähne der Klemme (verhindert Verdrehen),
// Wulst am Ende als Anschlag, Hohlkehle an der Wurzel.
//
// Druckhinweis: so wie modelliert drucken (Profil liegt auf dem Druckbett,
// Breite b in Z). Bei "vertikal" liegt die Platte flach auf dem Bett
// (Rillen und Wulst nur oben, Unterseite glatt).

$fn = 36;

// Variante: "horizontal" oder "vertikal"
variant = "horizontal";

// Brettdicke
tb = 19.2;
// Spiel zwischen Brett und Arm (ohne Rippen)
clearance = 0.3;
// Überdeckung: um so viel ist der Spalt an den Rippen enger als das Brett
squeeze = 0.3;
// Wandstärke der Arme / des Bodens
w = 3;
// Armlänge (wie weit der Clip über das Brett greift)
d = 15;
// Breite des Clips (= Backenbreite der Krokodilklemme)
b = 12;
// Anzahl Rippen
ribs = 3;
// Radius der Rippenrundung
rib_r = 0.8;
// Länge der Einführschräge oben
lead = 2;
// Öffnung oben an der Einführschräge
g_lead = tb + 1.5;
// Rundung der Außenkanten
r = 1;
// Rundung der inneren Ecken am Boden (klein, falls Brettkante gerundet)
ri = 0.6;

// --- Platte für die Krokodilklemme ---
// Plattendicke
tp = 3;
// Plattenlänge (ab Clipboden)
pl = 14;
// Plattenbreite bei "vertikal" (bei "horizontal" ist es b)
pw = 12;
// Wulst am Ende: Überstand je Seite und Länge
bulge_h = 0.8;
bulge_l = 2;
// Querrillen: Tiefe, Breite, Abstand, Start ab Clipboden
groove_d = 0.5;
groove_w = 1.2;
groove_p = 2;
groove_start = 3;
// Hohlkehle an der Plattenwurzel
f = 1.5;

g = tb + clearance;          // Spalt ohne Rippen
p = clearance + squeeze;     // wie weit eine Rippe in den Spalt ragt

total_x = 2*w + g;
total_y = w + d;
cx = total_x / 2;

module outer2d() {
    // offset(-r) dann offset(+r): Außenmaße bleiben exakt erhalten
    offset(r = r) offset(delta = -r)
        square([total_x, total_y]);
}

module gap2d() {
    offset(r = ri) offset(delta = -ri)
    polygon([
        [w,          w],
        [w + g,      w],
        [w + g,      w + d - lead],
        [w + g_lead, total_y + 1],
        [w,          total_y + 1]
    ]);
}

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

// Plattenprofil: u = Dickenrichtung, v = Länge nach außen (v=0: Clipboden).
// sym=true: Rillen/Wulst/Hohlkehle auf beiden Seiten (u mittig um 0),
// sym=false: nur auf der Oberseite (u von 0 bis tp).
module plate2d(sym) {
    u0 = sym ? -tp/2 : 0;
    u1 = u0 + tp;
    n = floor((pl - bulge_l - groove_w/2 - groove_start) / groove_p) + 1;

    module side_features(u_face, dir) {
        // Wulst am Ende
        translate([dir > 0 ? u_face - 0.01 : u_face - bulge_h, pl - bulge_l])
            offset(r = 0.4) offset(delta = -0.4)
                square([bulge_h + 0.01, bulge_l]);
        // Hohlkehle an der Wurzel
        difference() {
            translate([dir > 0 ? u_face - 0.01 : u_face - f, -0.01])
                square([f + 0.01, f]);
            translate([u_face + dir * f, f]) circle(r = f);
        }
    }
    module side_grooves(u_face, dir) {
        for (i = [0 : n - 1]) {
            v = groove_start + i * groove_p;
            polygon([
                [u_face + dir * 0.01, v - groove_w/2],
                [u_face - dir * groove_d, v],
                [u_face + dir * 0.01, v + groove_w/2]
            ]);
        }
    }

    difference() {
        union() {
            // reicht 0.5 in den Clipboden hinein
            translate([u0, -0.5])
                offset(r = 0.4) offset(delta = -0.4)
                    square([tp, pl + 0.5]);
            // Ecken an der Wurzel scharf lassen (im Boden verdeckt)
            translate([u0, -0.5]) square([tp, 1]);
            side_features(u1, 1);
            if (sym) side_features(u0, -1);
        }
        side_grooves(u1, 1);
        if (sym) side_grooves(u0, -1);
    }
}

if (variant == "horizontal") {
    linear_extrude(height = b)
        union() {
            clip2d();
            // u -> x (mittig), v -> -y
            translate([cx, 0]) mirror([0, 1]) plate2d(true);
        }
} else {
    linear_extrude(height = b)
        clip2d();
    // Platte flach auf dem Bett: u -> z, v -> -y, Breite pw in x
    translate([cx - pw/2, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = pw)
                rotate(90) plate2d(false);
}

// Brett zur Kontrolle (nur Vorschau)
%translate([w, w, -5]) cube([tb, d + 10, b + 10]);
