// Parametrischer Bilderrahmen
// Maße in mm

// --- Parameter ---
foto_breite  = 155;   // 15,5 cm
foto_hoehe   = 92;    // 9,2 cm
papier_dicke = 0.1;   // Normales Kopierpapier (~80g/m²)

// --- Foto (Papier) ---
color("white")
cube([foto_breite, foto_hoehe, papier_dicke]);
