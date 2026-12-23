# BendCAD workbench guide

Start it with `node viewer/live.mjs`, then open the address it prints. The start page lists every design; open one or make a new one.

To start from another CAD system's part, press **Open a file** on the start page or drop a STEP file on the window. Its units are read from the file, and the body then takes holes, fillets, booleans and drawings like any other. STEP assemblies, open surfaces and freeform surfaces are refused by name.

Every command is on the ribbon, and `Ctrl+K` searches all of them. `?` lists the shortcuts. A greyed command says what it needs when you point at it.

## Model

- **Sketch** draws on a face or a plane with lines, arcs, splines, ellipses, rectangles, slots and polygons, with dimensions and constraints.
- **Create** makes bodies: extrude, revolve, sweep, loft, sheet metal, primitives, and standard screws, bearings and gears.
- **Modify** adds holes, fillets, chamfers, shells, drafts, patterns, mirrors and joins.
  - A fillet or chamfer follows the smooth edges that run on from the one you pick, all round a rounded outline. Untick **Follow smooth edges** to take one edge only.
- **Parameters** name a size that several features share. Any size box also takes an expression.
- **Material** uses cited grades; the record and its table are shown with the mass.

The tree on the left holds the history. Double-click a feature to edit it, drag the bar to roll back, and right-click for everything else.

If a change cannot be built, the design is left as it was and the message says which feature refused and why.

## Assembly

- **Align** brings a face or axis of one body onto another.
- **Motion** turns a body about a round face or edge, or slides it along a straight edge or a flat face's direction.
  - Set the start, the end and how many positions to try, then press **Play** or drag the slider.
  - **Check for overlaps** tests each position against the rest of the assembly and colours the bar: green is clear, red cuts into another body.
  - For a turn about a vertical axis it also certifies the whole swing, not only the positions tried. Other motions are checked at the positions only, and the panel says so.
  - **Keep here** saves the position shown.
- **Check for overlaps** finds bodies that cut into each other now.

## Inspect and Simulate

- **Measure**, **Mass properties**, **Section view** and **Interference**.
- **Thinnest wall** gives the smallest thickness with a certified bound. **Tolerance study** certifies a body over every toleranced size.
- **Manufacturing checks** says whether a body can be milled, turned or printed.
- **Static load** shows stress and deflection. The colours never exceed the solved peak, which is printed with its certified or estimated label. **Vibration modes** gives natural frequencies.

Each result is labelled *certified*, *estimated* or *assumed*. Changing the design marks old results as out of date.

## Output

STEP (exact), 3MF, STL and OBJ, a dimensioned drawing as DXF, sheet metal flat patterns, and 4K pictures.

## Assistant

The panel on the right passes a request in plain words to the connected agent, together with what you have selected. Its edits go through the same checks as yours and undo the same way.
