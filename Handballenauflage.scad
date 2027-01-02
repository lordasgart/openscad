//Handballenauflage
//Erweitert die rechte vordere Ecke der ausziehbaren Tischplatte nach vorne und nach rechts.
//Wird von vorne aufgesteckt (ohne Schrauben) und zum Einschieben der Platte wieder abgezogen.
//
//Einbaulage: x nach rechts, y nach hinten, z nach oben
//Nullpunkt: vordere rechte Ecke der Holzplatte, Oberseite
//
//Querschnitt (Blick von rechts):
//
//     vorne                          hinten
//            ___-----___
//        _--            ---____ Lippe   |Mauspad
//      /              |================================
//     (               |  Tischplatte
//      \              |================================
//        --__         |_______________^__
//            ---________________________/  Klemmarm mit Rippe
//   y=-vorne         y=0    y=l_lippe   y=l_arm
//
//Druckhinweis: stehend auf der linken Stirnseite (ausrichtung="druck"), ohne Stuetzen, mit Brim.
//Die Schichten liegen dann in Biegerichtung des Klemmarms.

/* [Allgemein] */

//druck = auf der linken Stirnseite stehend, einbau = wie am Tisch (nur zum Ansehen)
ausrichtung="druck"; // [druck, einbau]
//true: kurzes Teststueck zum Pruefen von Klemmung und Schiene
passprobe=false;

/* [Auflage] */

//Erweiterung nach vorne
vorne=60;
//Erweiterung nach rechts ueber die Holzkante hinaus
rechts=70;
//Breite auf der Tischplatte (nach links)
links=130;
//Hoechste Stelle ueber der Tischplatte
h_kuppe=7;
//Abstand der hoechsten Stelle vor der Tischkante
y_kuppe=10;
//Dicke des Mauspads, die Lippe endet hinten auf dieser Hoehe
h_pad=2.8;
//Hoehe der vordersten Stelle (Nase) unter der Tischoberseite
z_nase=10;
//Radius der Ecke vorne rechts (Draufsicht)
r_ecke=45;
//Radius der Ecke hinten rechts (Draufsicht)
r_ecke_hinten=12;
//Abrundung der rechten Seite
r_seite=14;
//Rundung an der linken Stirnseite
r_ende=1.2;

/* [Tischplatte] */

//Dicke der Tischplatte (gemessen)
t=15.8;

/* [Schiene] */

//Hoehe der Schiene ueber der Tischplatte (gemessen)
schiene_oben=2.95;
//Blechdicke (gemessen)
blech=1.45;
//Breite des Blechschenkels unter der Platte (gemessen)
schenkel=12;
//Aussenkante der Schiene rechts neben dem Holz (gemessen, mit Spalt)
schiene_rechts=9.75;
//Luft nach oben und unten
luft_z=0.5;
//Luft seitlich
luft_x=1.25;

/* [Klemmung] */

//Laenge der Lippe auf der Tischplatte = Tiefe rechts neben der Schiene
//(so weit muss die Platte mindestens vor dem Pfosten stehen)
l_lippe=30;
//Laenge des Klemmarms unter der Tischplatte
l_arm=70;
//Dicke des Klemmarms
d_arm=6;
//Abstand der Klemmrippe von der Tischkante
y_rippe=58;
//Um so viel ragt die Rippe in die Tischplatte hinein (mehr = klemmt staerker)
vor_rippe=0.4;
//Radius der Klemmrippe
r_rippe=3;
//Einfuehrschraege an der Spitze des Klemmarms
schraege=2;
//Freistich in den Innenecken
r_frei=1;

$fn=64;

z_unten=-t-d_arm;
//Kanal fuer die Schiene
k_oben=schiene_oben+luft_z;
k_unten=-t-blech-luft_z;
k_rechts=schiene_rechts+luft_x;
k_links=-schenkel-luft_x;
//Lippe ueber der Schiene muss dicker auftragen
h_schiene=k_oben+2;

assert(links+rechts<=250, "zu hoch fuer den Drucker");
assert(vorne+l_arm<=220, "zu tief fuer den Drucker");
assert(h_schiene<=h_kuppe, "Kuppe niedriger als die Schienenabdeckung");
assert(k_unten-z_unten>=3, "Boden unter der Schiene zu duenn");
assert(y_rippe+r_rippe<l_arm-schraege, "Rippe zu nah an der Spitze");

function glatt(u)=let(v=min(1,max(0,u))) v*v*(3-2*v);
//Ruecknahme eines Viertelkreises mit Radius r, d = Abstand vom Ende
function rund(d,r)=d>=r ? 0 : r-sqrt(max(0,r*r-pow(r-d,2)));

n=32;

//Querschnitt (y,z) an der Stelle x, immer gleich viele Punkte
function schnitt(x)=
    let(
        dr=rechts-x,
        kl=rund(x+links, r_ende),
        ks=rund(dr, r_seite)/r_seite,
        yf=-vorne+rund(dr, r_ecke)+kl,
        yb=l_lippe-rund(dr, r_ecke_hinten),
        zo=-12*ks-kl,
        zu=z_unten+8*ks+kl,
        hb=h_pad+(h_schiene-h_pad)*glatt((x+40)/40),
        yk=-y_kuppe,
        a=yk-yf
    )
    concat(
        //hinten, Kante leicht gebrochen
        [[yb, zu], [yb, hb+zo-0.6], [yb-0.6, hb+zo]],
        //sanft ansteigend zur Kuppe
        [for (i=[1:n]) let(y=yb-0.6+(yk-yb+0.6)*i/n)
            [y, zo+hb+(h_kuppe-hb)*glatt(i/n)]],
        //Kuppe bis Nase
        [for (i=[1:n]) let(w=90*i/n)
            [yk-a*sin(w), -z_nase+(h_kuppe+zo+z_nase)*cos(w)]],
        //Nase bis Unterseite
        [for (i=[1:n]) let(w=90*i/n)
            [yf+0.8*a*(1-cos(w)), -z_nase-(-z_nase-zu)*sin(w)]]
    );

//Stuetzstellen in x, an den Enden dichter
xs=concat(
    [for (i=[0:6]) -links+r_ende*(1-cos(90*i/6))],
    [for (x=[-links+5:5:-45]) x],
    [for (x=[-40:2:rechts-r_ecke-1]) x],
    [for (i=[0:48]) rechts-r_ecke*(1-sin(90*i/48))]
);

module koerper()
{
    m=len(schnitt(0));
    s=len(xs);
    polyhedron(
        points=[for (x=xs) for (p=schnitt(x)) [x, p[0], p[1]]],
        faces=concat(
            [[for (j=[0:m-1]) j]],
            [[for (j=[m-1:-1:0]) (s-1)*m+j]],
            [for (i=[0:s-2]) for (j=[0:m-1]) let(k=(j+1)%m) each
                [[i*m+j, (i+1)*m+j, (i+1)*m+k], [i*m+j, (i+1)*m+k, i*m+k]]]
        ), convexity=6);
}

//Profil (y,z) entlang x ziehen
module entlang_x(x0, x1)
{
    translate([x0,0,0]) rotate([90,0,90]) linear_extrude(x1-x0) children();
}

module arm_profil(k=0)
{
    polygon([[-5, z_unten+k], [l_arm-2, z_unten+k], [l_arm-k, z_unten+2],
             [l_arm-k, -t-schraege], [l_arm-8, -t], [-5, -t]]);
    intersection()
    {
        translate([y_rippe, -t+vor_rippe-r_rippe]) circle(r=r_rippe);
        translate([0, -t-d_arm/2]) square([l_arm, d_arm]);
    }
}

module arm()
{
    //links neben dem Blechschenkel, Kante an der Druckplatte gebrochen
    stufen=8;
    for (i=[0:stufen-1])
        entlang_x(-links+i*r_ende/stufen, -links+(i+1)*r_ende/stufen+0.01)
            arm_profil(rund((i+0.5)*r_ende/stufen, r_ende));
    entlang_x(-links+r_ende, k_links) arm_profil();
}

module auflage()
{
    difference()
    {
        koerper();
        //Holzplatte
        translate([-links-1, 0, -t]) cube([links+1.5, 200, t]);
        //Schiene neben und ueber dem Holz
        translate([0, 0, k_unten]) cube([k_rechts, 200, k_oben-k_unten]);
        //Blechschenkel unter dem Holz
        translate([k_links, 0, k_unten]) cube([-k_links+1, 200, -t-k_unten+1]);
        //Freistiche
        for (z=[-r_frei, -t+r_frei])
            entlang_x(-links-1, 0.5) translate([0, z]) circle(r=r_frei);
    }
    arm();
}

module teil()
{
    if (passprobe) intersection()
    {
        auflage();
        translate([k_links-16, -14, -50]) cube([k_rechts+3-k_links+16, 200, 100]);
    }
    else auflage();
}

if (ausrichtung=="einbau")
{
    teil();
    //Tischplatte und Schiene zur Kontrolle (nur Vorschau)
    %translate([-250, 0, -t]) cube([250, 200, t]);
    %translate([1.25, 1.6, -t-blech]) cube([blech, 198, t+blech+schiene_oben]);
    %translate([1.25, 1.6, schiene_oben-blech]) cube([8.5, 198, blech]);
    %translate([1.25+blech-schenkel, 1.6, -t-blech]) cube([schenkel, 198, blech]);
}
else translate([0, 0, passprobe ? 16-k_links : links]) rotate([0,-90,0]) teil();
