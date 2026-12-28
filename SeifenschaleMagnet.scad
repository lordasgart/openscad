//SeifenschaleMagnet
//Polygonale Seifenschale (quer) zum Aufstecken auf den alten magnetischen
//Seifenhalter (SeifenhalterMagnet.scad). Wand bei x=0, Spitze Richtung +x.
//Von vorne gesehen ist links = -y.
use <SeifenhalterMagnet.scad>

//"schale"   = nur die Schale (Druck: so wie sie steht, mit Stützen)
//"zusammen" = Ansicht auf dem alten Halter
//"passprobe" = nur die Lasche, zum Testen des Sitzes
teil = "schale";

/* Alter Halter, Werte aus SeifenhalterMagnet.scad */
l = 75.8;
h = 11.15;
r = 15;

/* Schale */
//Breite (quer)
breite = 120;
//Höhe der Schale über dem alten Halter
hoehe = 25;
wand = 2.6;
//Bodenstärke an der tiefsten Stelle
boden = 2.6;
//Gefälle des Bodens von rechts nach links in mm
gefaelle = 5;
//Boden fällt zusätzlich von vorne/hinten zur Mittelrinne ab, in mm
rinne = 4;
//Ecken pro Ring (durch 4 teilbar, kleiner = kantiger)
ecken = 16;

/* Ablauf */
loch_d = 10;
loch_y = -36;
//Überstand der Tropfkante nach unten
tropf = 4;

/* Lasche */
//Länge ab Spitze nach hinten
lasche = 30;
lasche_wand = 3;
//Spiel seitlich und vorne
spiel = 0.3;
//Spiel oben und unten (nach Passprobe von 0.3 auf 0.05 verringert)
spiel_h = 0.05;

xm = l/2;
//Unterseite der Schale
z0 = h + spiel_h;
zoben = z0 + hoehe;

function hoch(v) = sign(v) * sqrt(abs(v));
//Punkt auf einem Superellipsen-Ring mit Halbachsen a (x) und c (y)
function ring(a, c, versatz=0) = [for (i=[0:ecken-1])
    let (w = (i+versatz)*360/ecken) [xm + a*hoch(cos(w)), c*hoch(sin(w))]];

//konvexer Körper aus beliebigen Punkten
module huelle(p) { hull() polyhedron(p, [[for (i=[0:len(p)-1]) i]]); }

function auf(p, z) = [for (q=p) [q[0], q[1], z]];

//Der mittlere Ring ist um eine halbe Ecke verdreht -> Dreiecksfacetten
module aussen() {
    huelle(concat(
        auf(ring(xm-10, breite/2-12), z0),
        auf(ring(xm-2.5, breite/2-3.5, 0.5), z0 + hoehe*0.5),
        auf(ring(xm, breite/2), zoben)));
}

module innen() {
    a = xm-10-wand;
    c = breite/2-12-wand;
    huelle(concat(
        [for (q=ring(a, c)) [q[0], q[1],
            z0 + boden + gefaelle*(q[1]+c)/(2*c) + rinne*abs(q[0]-xm)/a]],
        auf(ring(xm-2.5-wand, breite/2-3.5-wand, 0.5), z0 + hoehe*0.5),
        auf(ring(xm-wand, breite/2-wand), zoben),
        auf(ring(xm-wand, breite/2-wand), zoben+1)));
}

//Platz für den alten Halter
module halterraum() {
    translate([0,0,-spiel_h]) linear_extrude(h + 2*spiel_h)
        offset(delta=spiel, $fn=180) umriss();
}

//kantiger Umriss der Lasche, d = Abstand zum Halter
module laschenumriss(d) {
    n = 12;
    intersection() {
        hull() {
            offset(delta=d) polygon([[0,-46.3/2],[0,46.3/2],[l-r,15],[l-r,-15]]);
            translate([l-r,0]) rotate(180/n) circle(r=(r+d)/cos(180/n), $fn=n);
        }
        translate([l-lasche,-50]) square([lasche+50,100]);
    }
}

module laschenkoerper() {
    d = spiel + lasche_wand;
    zu = -spiel_h - lasche_wand;
    hull() {
        //Fase unten
        translate([0,0,zu]) linear_extrude(0.01) laschenumriss(d-2);
        translate([0,0,zu+2]) linear_extrude(z0+lasche_wand-zu-2) laschenumriss(d);
        //Bug läuft zum vorderen Rand der Schale hoch
        translate([l-lasche,-6,z0+hoehe*0.7]) cube([lasche-2,12,0.01]);
    }
}

module schale() {
    difference() {
        union() {
            aussen();
            laschenkoerper();
            //Tropfkante
            translate([xm,loch_y,z0-tropf])
                cylinder(d1=loch_d+4, d2=loch_d+10, h=tropf+0.5, $fn=8);
        }
        innen();
        halterraum();
        translate([xm,loch_y,z0-tropf-1]) cylinder(d=loch_d, h=50, $fn=8);
        //Trichter, damit am linken Rand kein Wasser stehen bleibt
        translate([xm,loch_y,z0+boden-1.5]) cylinder(d1=loch_d, d2=loch_d+9, h=3, $fn=8);
    }
}

if (teil == "passprobe") {
    intersection() {
        schale();
        translate([l-lasche,-25,-10]) cube([50,50,10+z0+2]);
    }
} else {
    schale();
    if (teil == "zusammen") color("dimgray") linear_extrude(h) umriss($fn=180);
}
