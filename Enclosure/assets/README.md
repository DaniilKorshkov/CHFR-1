# Assets usage conventions

Asset directory consists of procured parts, over which design development team does not have control over.

Assets consist of SCAD files that are produced in-house using publically available documentation and in-house measurements; or distributed under libre licences in order to avoid copyright infringements. Files are named after the part number as in Bill of Materials. References to documentation used are provided in the end of the program as comments

Rules from upstream directory regarding the use of OpenSCAD are applied to assets

In addition to upstream rules, each distance variable is referenced with a comment (either <code>// Ref: (n)</code>, <code>// Measurement</code> or <code>// Guesstimate</code>)