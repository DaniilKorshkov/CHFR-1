# OpenSCAD use conventions

Every individual part (for example, rotary encoder) is defined as individual module to ease the manipulation and import/export

Units of distance are millimeters strictly. All distances and other dimentions are defined in the beginning of the module using variables with sufficiently descriptive name  (for example, <code>rotary_encoder_mounting_hole_diameter=2.3</code>), introduction of distances without preliminary definition of variable is prohibited

Introduction of every geometric object is followed by a brief comment, describing the nature of object (for example, <code>cylinder(h=height,r=rad); // hole for screw mounting</code>)
