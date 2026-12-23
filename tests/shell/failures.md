# How moving faces can go wrong

Written before the code. Every line is exercised by `tests/shell/run.py`.

1. A wall is the wrong thickness: volume or area differs from the exact value.
2. Round walls move the wrong way: a hole grows when it must shrink, a boss the reverse.
3. A rounded corner keeps its radius, so the wall is thick or thin at the corner.
4. A smooth join (flat wall to rounding) opens up or gains a step.
5. A tapered wall is moved along the wrong direction, so the wall is thinner than asked.
6. A tip (cone apex) is lost.
7. An open face leaves a skin, or cuts past the rim.
8. A moved or turned body is treated as if it were still at the origin.
9. The wall is thicker than the part or its rounding: a turned-inside-out cavity is accepted.
10. The result is not a closed solid, or another CAD system cannot read it.
11. Only one face of a smooth chain is tapered and the rest is left behind.
12. A refused request changes the design.
13. The kernel says "ok" with a volume that its own mesh contradicts.
14. The wall is as thick as an outside rounding, or thicker: the inside corner must come out sharp, not refused and not inverted.
15. Growth fills an inside rounding: its corner must come out sharp.
16. A rounding is dropped although the faces beside it never meet (a slot end).
