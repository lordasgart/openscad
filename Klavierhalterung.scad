/*
 * Klavierhalterung — Piano bracket
 *
 * GEOMETRY (y-z cross-section, extruded along x by `length`):
 *
 *   Body: trapezoid with 4 independent z-corners
 *     y=0..width,  z varies per corner (z_bl, z_br, z_tr, z_tl)
 *     Front face at y=0, back face at y=width
 *
 *   Plate: sits on top of body, parallel to body's top edge (z_tl→z_tr slope)
 *     Extends from y=0 (front, flush with body) to y=plate_total_y (80 mm default)
 *     Thickness plate_t is measured PERPENDICULAR to the slope — requires
 *     the unit normal computed from the top edge:
 *       dz_top = z_tr - z_tl
 *       L_top  = sqrt(width² + dz_top²)
 *       perp_y = -dz_top / L_top   (y-component of outward normal)
 *       perp_z =  width  / L_top   (z-component of outward normal)
 *     The four plate corners in [y, z]:
 *       front-bottom: [0,              z_tl]
 *       back-bottom:  [plate_total_y,  z_tl + dz_top/width * plate_total_y]
 *       back-top:     back-bottom + plate_t * [perp_y, perp_z]
 *       front-top:    front-bottom + plate_t * [perp_y, perp_z]
 *
 *   Hole: cylinder along z, centered at [x=length/2, y=width/2],
 *     from z=-1 through body and plate (h = max(z_tl,z_tr) + plate_t + 2).
 *
 * COORDINATE SYSTEM:
 *   x = extrusion direction (0 → length)
 *   y = width direction of cross-section (0 = front/Vorderkante)
 *   z = height
 *
 * rotate([90,0,90]) maps 2D polygon [py, pz] → 3D [y, z], extrusion → x.
 */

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
