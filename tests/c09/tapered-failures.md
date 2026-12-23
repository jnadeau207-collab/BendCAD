# Fillet with a changing radius: ways it can fail

1. The surface is a fitted patch, so the radius at either end is only approximately the one asked for.
2. The end arcs are not on the surface, or the surface is not tangent to the walls.
3. The radius grows the wrong way along the edge.
4. An inside edge is cut instead of filled, or the reverse.
5. Walls that do not meet at a right angle get the right-angle shape.
6. A moved or rotated body gives a different volume.
7. The result cannot take a further cut through the blended face.
8. Another CAD kernel reads a different volume, or a surface that is not a cone.
