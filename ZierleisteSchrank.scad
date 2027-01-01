//ZierleisteSchrank
//Winkelleiste zum Abdecken der abgeplatzten Oberkante einer Schrank-Seitenwand.
//Wird mit drei Zapfen in die vorhandenen 5mm-Loecher gesteckt, liegt oben auf der Wand auf.
//
//Querschnitt (Blick auf die Stirnseite, eingebaut):
//
//       .-----------------   d_oben
//      (  .---------------
//      |  |
//      |  |====  Zapfen       Seitenwand (t_wand)
//      |__|
//     d_seite
//
//Druckhinweis: Sichtseite liegt auf der texturierten Platte (z=0), Zapfen zeigen nach oben,
//keine Stuetzen. Die Leiste ist laenger als das Druckbett und daher zweigeteilt: eine Zunge
//unter der Oberseite greift in das andere Teil (kleben). Fuer stabile Zapfen: 5-6 Wandlinien.
//
//Modellkoordinaten = Drucklage: x entlang der Leiste, y=0 Unterkante der Blende
//(y zeigt eingebaut nach oben), z=0 Sichtseite (z zeigt eingebaut in die Wand hinein).

/* [Ansicht] */

//beide = beide Teile druckfertig, passprobe = Teil 1 nur bis Zapfenhoehe, einbau = mit Seitenwand
teil="beide"; // [beide, teil1, teil2, passprobe, einbau]
//true = Leiste fuer die gegenueberliegende Seitenwand (Fuge liegt dann an beiden gleich)
gespiegelt=false;

/* [Seitenwand, gemessen] */

//Breite der Seitenwand
b_wand=347;
//Dicke der Seitenwand
t_wand=33;
//Lochdurchmesser
d_loch=5;
//Oberkante bis Lochrand
loch_oben=17.1;
//Abstand mittleres Loch zu den aeusseren, Lochrand zu Lochrand
loch_abstand=150.3;
//Seitenkante bis Lochrand (nur Kontrolle, die Lochreihe wird mittig gesetzt)
loch_seite=15.5;

/* [Leiste] */

//Hoehe der Blende an der Seite, ab Oberkante Holz nach unten
h_seite=25;
//Auflage oben auf der Wand (t_wand = buendig mit der anderen Seite)
b_oben=33;
//Materialstaerke an der Seite
d_seite=3;
//Materialstaerke oben
d_oben=3;
//Rundung der Ecke
r_ecke=3;
//Flachster Winkel der Rundung zur Druckplatte (90-Grad-Bogen waere unten kaum druckbar)
anlauf=30;
//Fase an den uebrigen Aussenkanten
fase=0.5;

/* [Zapfen] */

//Laenge der Zapfen (muss kleiner als die Lochtiefe sein!)
l_zapfen=8;
//Spiel im Durchmesser
spiel_zapfen=0.3;
//Einfuehrfase an der Spitze
fase_zapfen=0.8;

/* [Teilung] */

//false = in einem Stueck (braucht ein langes Druckbett)
geteilt=true;
//Fuge so weit neben der Mitte (in der Mitte sitzt ein Zapfen)
fuge_versatz=18;
//Laenge der Zunge
l_zunge=12;
//Dicke der Zunge
d_zunge=1.4;
//Spiel rund um die Zunge
spiel_zunge=0.15;
//Spalt in der Fuge
spalt=0.1;

/* [Hidden] */
$fn=64;
e=0.01;
h_ges=h_seite+d_oben;
t_ges=d_seite+b_oben;
x_fuge=b_wand/2+fuge_versatz;
achse=loch_abstand+d_loch;
loecher_x=[b_wand/2-achse, b_wand/2, b_wand/2+achse];
y_loch=h_seite-loch_oben-d_loch/2;
d_zapfen=d_loch-spiel_zapfen;

echo(str("Seitenkante bis Lochrand: gerechnet ", loecher_x[0]-d_loch/2, ", gemessen ", loch_seite));
echo(str("Laenge Teil 1 mit Zunge: ", x_fuge+l_zunge, ", Teil 2: ", b_wand-x_fuge));
assert(y_loch-d_zapfen/2 >= 1, "h_seite zu klein: Zapfen ragt ueber die Unterkante hinaus");
assert(d_zunge+spiel_zunge < d_oben-0.8, "d_zunge zu dick fuer d_oben");
assert(!geteilt || fuge_versatz > d_loch/2+1, "Fuge liegt im mittleren Zapfen");

//Aussenumriss in (y,z), Ecke bei y=h_ges/z=0 gerundet
module umriss() {
    //Bogen ab Winkel anlauf, darunter laeuft seine Tangente bis zur Druckplatte
    z0=r_ecke*(1-cos(anlauf));
    y0=h_ges-r_ecke+r_ecke*sin(anlauf);
    polygon(concat(
        [[fase,0], [y0-z0/tan(anlauf),0]],
        [for(i=[0:16]) let(a=anlauf+(90-anlauf)*i/16)
            [h_ges-r_ecke+r_ecke*sin(a), r_ecke*(1-cos(a))]],
        [[h_ges,t_ges-fase], [h_ges-fase,t_ges], [0,t_ges], [0,fase]]));
}

//Umriss (y,z) entlang x ausziehen
module ziehen(x0, x1) {
    translate([x0,0,0]) rotate([90,0,90]) linear_extrude(x1-x0) children();
}

module leiste() {
    difference() {
        hull() {
            ziehen(fase, b_wand-fase) umriss();
            ziehen(0, b_wand) offset(delta=-fase) umriss();
        }
        //Platz der Seitenwand
        translate([-1,-1,d_seite]) cube([b_wand+2, h_seite+1, t_ges]);
    }
    for(x=loecher_x) translate([x,y_loch,d_seite-e]) {
        cylinder(d=d_zapfen, h=l_zapfen-fase_zapfen+e);
        translate([0,0,l_zapfen-fase_zapfen])
            cylinder(d1=d_zapfen, d2=d_zapfen-2*fase_zapfen, h=fase_zapfen+e);
    }
}

//Zunge auf der Holzseite der Oberseite, unten 45 Grad schraeg (ohne Stuetzen druckbar)
//s = Aufmass fuer die Nut
module zunge(s=0) {
    l=l_zunge+2*s;
    translate([x_fuge,h_seite+d_zunge+s,0]) rotate([90,0,0])
        linear_extrude(d_zunge+s+(s>0 ? 1 : 0))
            polygon([[-1,d_seite-s], [0,d_seite-s], [l,d_seite-s+l],
                     [l,t_ges-fase+(s>0 ? 5 : 0)], [-1,t_ges-fase+(s>0 ? 5 : 0)]]);
}

module teil1() {
    if(geteilt) {
        intersection() {
            leiste();
            translate([-1,-1,-1]) cube([x_fuge+1, h_ges+2, t_ges+2]);
        }
        zunge();
    }
    else leiste();
}

module teil2() {
    if(geteilt) difference() {
        leiste();
        translate([-1,-1,-1]) cube([x_fuge+spalt+1, h_ges+2, t_ges+2]);
        zunge(spiel_zunge);
    }
}

module seitenwand() {
    difference() {
        translate([0,h_seite-120,d_seite]) cube([b_wand,120,t_wand]);
        for(x=loecher_x) translate([x,y_loch,d_seite-1]) cylinder(d=d_loch, h=l_zapfen+3);
    }
}

//Spiegelt ein Teil der Laenge l, es bleibt dabei im positiven Bereich
module spiegeln(l) {
    if(gespiegelt) translate([l,0,0]) mirror([1,0,0]) children();
    else children();
}

module druck1() {
    spiegeln(geteilt ? x_fuge+l_zunge : b_wand) teil1();
}

module druck2() {
    spiegeln(b_wand-x_fuge) translate([-x_fuge,0,0]) teil2();
}

if(teil=="teil1") druck1();
else if(teil=="teil2") druck2();
else if(teil=="passprobe") intersection() {
    druck1();
    translate([-1,-1,-1]) cube([b_wand+2, h_ges+2, d_seite+l_zapfen+1]);
}
else if(teil=="einbau") rotate([90,0,0]) spiegeln(b_wand) {
    color("SteelBlue") teil1();
    color("LightSteelBlue") teil2();
    color("BurlyWood") seitenwand();
}
else {
    druck1();
    translate([0,h_ges+8,0]) druck2();
}
