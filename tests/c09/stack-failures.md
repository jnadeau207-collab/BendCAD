# Ways a feature on top of another feature can be wrong

1. The kernel refuses a feature because the body below it is not a plain extrusion.
2. It never answers: a cut that crosses the smooth line of a blend sends the check into an endless search.
3. The volume is wrong where the cut crosses two faces of different kinds.
4. The result is not closed, or another CAD kernel reads a different volume.
5. A face cannot be found because an earlier feature renamed it.
