/* [Dimensions] */

// Width in y direction
width = 7.4;    // [1:0.1:50]

// Extrusion length along x
length = 9.5;//39.5;  // [1:0.5:200]

// Z at bottom-left corner
z_bl = 0;       // [0:0.1:20]

// Z at bottom-right corner
z_br = 1;       // [0:0.1:20]

// Z at top-right corner
z_tr = 3.9;     // [0:0.1:20]

// Z at top-left corner
z_tl = 2.9;     // [0:0.1:20]

// Hole diameter
hole_d = 4.6;   // [1:0.1:20]

/* [Quality] */
$fn = 64;

module klavierhalterung() {
    difference() {
        rotate([90, 0, 90])
        linear_extrude(height = length)
        polygon(points = [
            [0,     z_bl],
            [width, z_br],
            [width, z_tr],
            [0,     z_tl]
        ]);

        translate([length/2, width/2, -1])
        cylinder(d = hole_d, h = max(z_tl, z_tr) + 2);
    }
}

klavierhalterung();
