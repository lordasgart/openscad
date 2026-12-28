//SeifenhalterMagnet
//Umriss von oben nach Scan_20261227.pdf, Wandseite liegt bei x=0
$fn=180;

//Länge Wand bis Spitze
l=75.8;
//Breite an der Wand
b=46.3;
//Höhe / Dicke
h=11.15;
//Radius der Spitze (per Passprobe am Halter bestätigt)
r=15;

module umriss() {
    //hull legt die Seiten automatisch tangential an den Kreis
    hull() {
        polygon([[0,-b/2], [0,b/2], [l-r,0]]);
        translate([l-r,0]) circle(r=r);
    }
}

//true: flacher U-Rahmen zum Aufschieben auf den Halter (Passprobe)
//false: der Halter selbst als Vollkörper
passprobe=false;
//Spiel ringsum zwischen Halter und Rahmen
spiel=0.3;
//Stegbreite und Höhe des Rahmens
steg=4;
hp=3;

//Rahmen um den Umriss, zur Wand hin offen
module rahmen() {
    difference() {
        offset(delta=spiel+steg) umriss();
        offset(delta=spiel) umriss();
        //alles hinter der Wandebene abschneiden
        translate([-50,-b]) square([50,2*b]);
    }
}

if (passprobe) linear_extrude(hp) rahmen();
else linear_extrude(h) umriss();
