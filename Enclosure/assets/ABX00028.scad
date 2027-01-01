board_length=43.2;
board_width=18;
board_height=1.6;

mounting_hole_diameter=1.8;
mounting_hole_rectangle_length=40.64;
mounting_hole_rectangle_width=15.24;

one_side_pin_count = 15;
pin_separation = 2.54;
pin_row_separation = 15.24;
pin_diameter = 1;

micro_usb_length = 5.71;
micro_usb_width = 7.48;
micro_usb_height = 2.35;

text_horizontal_displacement = 2;
text_vertical_displacement = -0.25;


left_side_pinout = ["D13", "3V3", "ARF", "A0", "A1", "A2", "A3", "A4", "A5", "A6", "A7", "+5V", "RST", "GND", "VIN"];
right_side_pinout = ["D12", "D11", "D10", "D9", "D8", "D7", "D6", "D5", "D4", "D3", "D2", "GND", "RST", "RX", "TX"];

module board(){
    color("Navy")
    cube([board_length,board_width,board_height]);

    color("Gray")
    translate([0,(board_width/2-micro_usb_width/2),board_height])
    cube([micro_usb_length,micro_usb_width,micro_usb_height]);

    
    
    translate([(board_length/2 - pin_separation*(one_side_pin_count-1)/2),
    (board_width/2 - pin_row_separation/2),0])
    for(i=[0:1:one_side_pin_count-1])
        translate([i*pin_separation,0,0]) {
            color("Gold")
            cylinder(h=board_height,r=(pin_diameter+0.3)/2,$fn=100);
            
            color("White"){
            
            translate([pin_diameter/2, text_horizontal_displacement, board_height+text_vertical_displacement])
            rotate([0,0,90])
                text(left_side_pinout[i], size=1.0, halign="center");
            
            translate([-pin_diameter/2, text_horizontal_displacement, -text_vertical_displacement])
            rotate([180,0,90])
                text(left_side_pinout[i], size=1.0, halign="center");}
        }
    
    translate([(board_length/2 - pin_separation*(one_side_pin_count-1)/2),
    (board_width/2 + pin_row_separation/2),0])
    for(i=[0:1:one_side_pin_count-1])
        translate([i*pin_separation,0,0]) {
            color("Gold")
            cylinder(h=board_height,r=(pin_diameter+0.3)/2,$fn=100);
            
            color("White"){
            
            translate([pin_diameter/2, -text_horizontal_displacement, board_height+text_vertical_displacement])
            rotate([0,0,90])
                text(right_side_pinout[i], size=1.0, halign="center");
            
             translate([-pin_diameter/2, -text_horizontal_displacement, -text_vertical_displacement])
            rotate([180,0,90])
                text(right_side_pinout[i], size=1.0, halign="center");}
        }
};

difference(){
    board();
    
    translate([(board_length/2 + mounting_hole_rectangle_length/2),
    (board_width/2 + mounting_hole_rectangle_width/2),-0.5])cylinder(h=board_height+1,r=mounting_hole_diameter/2,$fn=100);
    
    translate([(board_length/2 + mounting_hole_rectangle_length/2),
    (board_width/2 - mounting_hole_rectangle_width/2),-0.5])cylinder(h=board_height+1,r=mounting_hole_diameter/2,$fn=100);
    
    translate([(board_length/2 - mounting_hole_rectangle_length/2),
    (board_width/2 + mounting_hole_rectangle_width/2),-0.5])cylinder(h=board_height+1,r=mounting_hole_diameter/2,$fn=100);
    
    translate([(board_length/2 - mounting_hole_rectangle_length/2),
    (board_width/2 - mounting_hole_rectangle_width/2),-0.5])cylinder(h=board_height+1,r=mounting_hole_diameter/2,$fn=100);
    
    translate([(board_length/2 - pin_separation*(one_side_pin_count-1)/2),
    (board_width/2 - pin_row_separation/2),-0.5])
    for(i=[0:1:one_side_pin_count-1])
        translate([i*pin_separation,0,0])
        cylinder(h=board_height+1,r=pin_diameter/2,$fn=100);
    
    translate([(board_length/2 - pin_separation*(one_side_pin_count-1)/2),
    (board_width/2 + pin_row_separation/2),-0.5])
    for(i=[0:1:one_side_pin_count-1])
        translate([i*pin_separation,0,0])
        cylinder(h=board_height+1,r=pin_diameter/2,$fn=100);
    
   };
 