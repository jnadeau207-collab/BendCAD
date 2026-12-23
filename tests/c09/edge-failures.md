# Ways a straight-edge blend can be wrong

1. The volume is wrong: the arc is not the rolling-ball arc, or a slanted end is cut by the wrong ellipse.
2. An inside corner removes material, or an outside corner adds it.
3. The blend leaves extra faces: the top or bottom is split into pieces.
4. Names of untouched faces change, so later features lose their face.
5. A tapered fillet is not an exact cone.
6. The radii are swapped end for end.
7. A blend that runs into a hole or a second edge produces a broken body instead of a correct one or a named refusal.
8. A radius larger than the neighbouring face is accepted.
9. A second blend, a pad or a hole on a blended body fails.
10. The boundary is not closed, or another CAD kernel reads a different volume from the STEP file.
11. A chamfer is not flat or its setback is not equal on both faces.
12. The blend takes longer than a person will wait.
