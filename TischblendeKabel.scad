//TischblendeKabel
//Aufsteckblende fuer die Hinterkante einer Tischplatte, damit das Tastaturkabel geschmeidig
//darueber gleitet. Haelt durch Klemmen, zwei Schraubloecher (Unterseite) als Reserve.
//
//Querschnitt (Blick auf die Stirnseite, x quer zur Tischkante, z nach oben):
//
//      Tischseite                 hinten
//            Lippe  ____
//      __________---    ---.
//      ====================  \      grosse Rundung (Kabel)
//        Tischplatte       |  |
//      ====================   |
//            __^___________  /
//           /__________\/__./       kleine Rundung
//           Rippe    Schraube
//   x=-l_lippe           x=0     x=nase       z=0: Unterseite Tischplatte
//
//Druckhinweis: stehend auf der Stirnseite (ausrichtung="druck"), ohne Stuetzen, mit Brim.
//Die Schichten liegen dann in Biegerichtung der Klemme und in Gleitrichtung des Kabels.

/* [Allgemein] */

//Breite der Blende entlang der Tischkante
breite=150;
//druck = auf der Stirnseite stehend, einbau = wie am Tisch (nur zum Ansehen)
ausrichtung="druck"; // [druck, einbau]
//true: kurzes Teststueck ohne Loecher zum Pruefen der Klemmung
passprobe=false;
//Breite des Teststuecks
breite_probe=15;

/* [Tischplatte] */

//Dicke der Tischplatte (gemessen)
t=15.9;

/* [Rundung] */

//Wie weit die Blende hinter die Tischkante ragt
nase=16;
//Kleine Rundung unten hinten (der Rest der Hoehe wird zur grossen Rundung oben)
r_unten=5;
//Rundung der aeusseren Kanten an den beiden Stirnseiten
r_ende=1.2;

/* [Klemmung] */

//Laenge der Lippe auf der Tischplatte
l_lippe=30;
//Dicke der Lippe an der Tischkante (laeuft nach vorne duenn aus)
d_oben=2.5;
//Dicke der Lippe an der Spitze
kante=0.8;
//Um so viel ist die Spitze der Lippe nach unten vorgespannt (liegt aufgesteckt dann plan an)
vor_lippe=0.7;
//Laenge des unteren Klemmarms
l_arm=25;
//Dicke des unteren Klemmarms
d_unten=3.2;
//Abstand der Klemmrippe von der Tischkante
x_rippe=20;
//Um so viel ragt die Klemmrippe in die Tischplatte hinein (mehr = klemmt staerker)
vor_rippe=0.3;
//Radius der Klemmrippe
r_rippe=2;
//Einfuehrschraege an der Spitze des Klemmarms
schraege=1.2;
//Freistich in den Innenecken (gegen Bruch, und Platz fuer die scharfe Tischkante)
r_frei=1;

/* [Schrauben, Spax 3x15 Senkkopf] */

loecher=true;
//Laenge der Schraube (nur zur Kontrolle, dass sie oben nicht herauskommt)
l_schraube=15;
//Durchgangsloch
d_loch=3.4;
//Durchmesser der Senkung (Kopf 6mm + Spiel)
d_kopf=6.4;
//Um so viel sitzt der Kopf versenkt
versenkt=0.3;
//Abstand der Loecher von der Tischkante
x_loch=11;
//Abstand der Loecher von den Stirnseiten
rand_loch=25;

$fn=96;

//Gesamthoehe
h=d_unten+t+d_oben;
b=passprobe ? breite_probe : breite;
//Hoehe des Senkkegels (90 Grad)
h_kegel=(d_kopf-d_loch)/2;
//Wie tief die Schraube ins Holz geht
tiefe_holz=l_schraube-(d_unten-versenkt);

assert(r_unten<=nase && r_unten<h, "r_unten zu gross");
assert(x_rippe+r_rippe<l_arm, "Rippe liegt ausserhalb des Klemmarms");
assert(schraege<d_unten, "Einfuehrschraege dicker als der Klemmarm");
assert(r_ende<d_oben && 2*r_ende<b, "r_ende zu gross");
assert(!loecher || tiefe_holz<=t-2, "Schraube kommt fast durch die Tischplatte");
assert(!loecher || versenkt+h_kegel<d_unten, "Senkung tiefer als der Klemmarm");
assert(!loecher || x_loch+d_kopf/2<x_rippe-r_rippe, "Loch trifft die Klemmrippe");

//Aussenkontur, k = Ruecknahme fuer die Rundung an den Stirnseiten
module aussen(k=0)
{
    //Lippe wird proportional duenner, damit die Spitze nicht verschwindet
    top=t+d_oben-k;
    ks=kante*(d_oben-k)/d_oben;
    zs=t-vor_lippe;
    xn=nase-k;
    //Mittelpunkt der Rundungen
    zm=-d_unten+r_unten;
    ru=r_unten-min(k, r_unten);
    n=$fn/2;
    polygon(concat(
        [[-l_lippe, zs], [-l_lippe, zs+ks/2], [-l_lippe+ks, zs+ks]],
        //grosse Rundung, tangential an Oberseite und Rueckseite
        [for (i=[0:n]) let(a=90-90*i/n) [xn*cos(a), zm+(top-zm)*sin(a)]],
        //kleine Rundung unten
        [for (i=[1:n]) let(a=-90*i/n) [xn-ru+ru*cos(a), zm+(r_unten-k)*sin(a)]],
        //Klemmarm mit Einfuehrschraege
        [[-l_arm+1, -d_unten+k], [-l_arm, -d_unten+max(k,1)],
         [-l_arm, -min(schraege, d_unten-1.2)], [-x_rippe-r_rippe/2, 0], [0, 0], [0, t]]
    ));
}

module profil(k=0)
{
    difference()
    {
        aussen(k);
        //Freistiche in den Innenecken, nur in die Nase hinein
        for (z=[r_frei, t-r_frei]) translate([0, z]) circle(r=r_frei);
    }
    //Klemmrippe
    intersection()
    {
        translate([-x_rippe, vor_rippe-r_rippe]) circle(r=r_rippe);
        translate([-l_arm, -d_unten/2]) square([l_arm, d_unten]);
    }
}

module koerper()
{
    //Rundung der Stirnseiten in Stufen von etwa einer Druckschicht
    n=r_ende>0 ? ceil(r_ende/0.15) : 0;
    s=n>0 ? r_ende/n : 0;
    if (n>0) for (i=[0:n-1])
    {
        k=r_ende-sqrt(pow(r_ende,2)-pow(r_ende-(i+0.5)*s,2));
        for (z=[i*s, b-(i+1)*s])
            //minimal ueberlappen, damit ein zusammenhaengender Koerper entsteht
            translate([0,0,z==i*s ? z : z-0.01]) linear_extrude(s+0.01) profil(k);
    }
    translate([0,0,r_ende]) linear_extrude(b-2*r_ende) profil();
}

//Senkloch von der Unterseite durch den Klemmarm
module loch()
{
    rotate([-90,0,0])
    {
        translate([0,0,-1]) cylinder(d=d_loch, h=d_unten+2);
        translate([0,0,-1]) cylinder(d=d_kopf, h=versenkt+1);
        translate([0,0,versenkt]) cylinder(d1=d_kopf, d2=d_loch, h=h_kegel);
    }
}

module blende()
{
    difference()
    {
        koerper();
        if (loecher && !passprobe)
            for (z=[rand_loch, b-rand_loch]) translate([-x_loch, -d_unten, z]) loch();
    }
}

if (ausrichtung=="einbau")
{
    rotate([90,0,0]) blende();
    //Tischplatte zur Kontrolle (nur Vorschau)
    %translate([-80,-b-20,0]) cube([80,b+40,t]);
}
else blende();
