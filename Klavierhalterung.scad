/* [Dimensions] */

// Width of polygon in y direction
width = 7.4;    // [1:0.1:50]

// Extrusion length along x
length = 39.5;  // [1:0.5:200]

// Z at bottom-left corner
z_bl = 0;       // [0:0.1:20]

// Z at bottom-right corner
z_br = 1;       // [0:0.1:20]

// Z at top-right corner
z_tr = 4.0;     // [0:0.1:20]

// Z at top-left corner
z_tl = 3.4;     // [0:0.1:20]

// Hole diameter
hole_d = 4.6;   // [1:0.1:20]

/* [Plate] */

// Total plate length in y direction
plate_total_y = 80;  // [10:1:300]

// Plate thickness (perpendicular to top edge slope)
plate_t = 3;    // [0.5:0.1:20]

/* [Quality] */
$fn = 64;

// --- Derived: top-edge normal for perpendicular plate thickness ---
dz_top   = z_tr - z_tl;
L_top    = sqrt(width*width + dz_top*dz_top);
perp_y   = -dz_top / L_top;   // y-component of unit normal
perp_z   =  width  / L_top;   // z-component of unit normal

// Z at the back-bottom corner of the plate (slope extended to plate_total_y)
z_plate_back = z_tl + dz_top / width * plate_total_y;

module body() {
    rotate([90, 0, 90])
    linear_extrude(height = length)
    polygon(points = [
        [0,     z_bl],
        [width, z_br],
        [width, z_tr],
        [0,     z_tl]
    ]);
}

module plate() {
    rotate([90, 0, 90])
    linear_extrude(height = length)
    polygon(points = [
        [0,                                  z_tl        ],
        [plate_total_y,                      z_plate_back],
        [plate_total_y + plate_t * perp_y,   z_plate_back + plate_t * perp_z],
        [              + plate_t * perp_y,   z_tl         + plate_t * perp_z]
    ]);
}

module klavierhalterung() {
    difference() {
        union() {
            body();
            plate();
        }
        translate([length/2, width/2, -1])
        cylinder(d = hole_d, h = max(z_tl, z_tr) + plate_t + 2);
    }
}

klavierhalterung();
