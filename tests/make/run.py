import json
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
BIN = os.environ.get('BENDCAD_BIN', '/home/jesse/bc/bendcad')
WORK = os.environ.get('MAKE_WORK', '/var/tmp/make-e2e')
OUT = os.environ.get('MAKE_OUT', os.path.join(ROOT, 'docs', 'receipts', 'make', 'make.json'))

HEX = ('(node 1000 (prism 0 10 (region (path 3.1754264805429417 0 (line 1.5877132402714709 2.75) (line -1.5877132402714709 2.75) '
       '(line -3.1754264805429417 0) (line -1.5877132402714709 -2.75) (line 1.5877132402714709 -2.75)))) (intent create any 0 1 0))')
RECT = '(region (path 10 5 (line 30 5) (line 30 25) (line 10 25)))'
RRECT = ('(region (path 13 5 (line 27 5) (arc 27 8 3 30 8 ccw) (line 30 22) (arc 27 22 3 27 25 ccw) (line 13 25) '
         '(arc 13 22 3 10 22 ccw) (line 10 8) (arc 13 8 3 13 5 ccw)))')
PASS = r'status=pass'
def HOLLOW(x, y, z):
    return ['(node 1 (box 60 40 30) (intent create any any any any))', f'(node 2 (box {x} {y} {z}) (intent create any any any any))',
            f'(node 3 (move 2 {30 - x / 2} {20 - y / 2} 10) (intent same any any any any))', '(node 4 (difference 1 3) (intent remove any any any any))']


CASES = [
    dict(name='mill_plate_holes', process='mill', node=2, verdict='makeable', why='drilled holes, a counterbore and an open top are all reachable with held tools', edits=[
        '(node 1 (box 60 40 8) (intent create any 0 1 0))',
        '(node 2 (holes 1 (face 1 n1.c0.top) through (hole 8 8 3) (hole 52 8 3) (hole 52 32 3) (hole 8 32 3) (counterbore M5 30 20)) (intent remove any any 1 5))'],
        expect=[(r'cylinder hole d=6 setup=[+-]z depth=8 tool="drill 6 jobber l2=57 \(ISO 235\)" status=pass', 4),
                (r'cylinder hole d=5\.5 setup=[+-]z depth=8 tool="drill 5\.5 jobber l2=57', 1),
                (r'cylinder hole d=10 setup=\+z depth=\S+ tool="drill 10 jobber', 1),
                (r'plane floor setup=\+z depth=0 tool="end mill 20 lc=38', 1)]),
    dict(name='mill_c_bore', process='mill', node=2, verdict='makeable', why='a hole that breaks out of a side still wraps more than half its circumference and is drilled',
         edits=['(node 1 (box 20 20 10) (intent create any 0 1 0))', '(node 2 (holes 1 (face 1 n1.c0.top) through (hole 2 10 3)) (intent remove any any 1 0))'],
         expect=[(r'cylinder hole d=6 setup=[+-]z depth=10 tool="drill 6 jobber l2=57 \(ISO 235\)" status=pass', 1)]),
    dict(name='mill_pocket_sharp', process='mill', node=2, verdict='not-makeable', why='a rectangular pocket has four sharp inside corners along the tool axis',
         edits=['(node 1 (box 40 30 10) (intent create any 0 1 0))', '(node 2 (pocket 1 (face 1 0 top) 4 %s) (intent remove any any 1 0))' % RECT],
         expect=[(r'make corner edge=\d+ faces=\S+ at=\S+ along=\(0,0,[+-]?1\) why=sharp-inside-corner: .* status=fail$', 4)]),
    dict(name='mill_pocket_through_sharp', process='mill', node=2, verdict='not-makeable', why='the same pocket cut through still has four sharp inside corners along the tool axis, reached from both ends',
         edits=['(node 1 (box 40 30 10) (intent create any 0 1 0))', '(node 2 (pocket 1 (face 1 0 top) through %s) (intent remove any any 1 any))' % RECT],
         expect=[(r'make corner edge=\d+ faces=\S+ at=\S+ along=\(0,0,[+-]?1\) why=sharp-inside-corner: .* status=fail$', 4)]),
    dict(name='mill_profile_square_hole', process='mill', node=1, verdict='not-makeable', why='a square through hole drawn in a prism profile has four sharp inside corners',
         edits=['(node 1 (prism 0 8 (region (path 0 0 (line 30 0) (line 30 30) (line 0 30)) (path 14 10 (line 16 10) (line 16 20) (line 14 20)))) (intent create any 0 1 1))'],
         expect=[(r'make corner edge=\d+ faces=\S+ at=\S+ along=\(0,0,[+-]?1\) why=sharp-inside-corner: .* status=fail$', 4)]),
    dict(name='mill_profile_open_slot', process='mill', node=1, verdict='makeable', why='a 2 mm slot open at the edge of a prism outline: no end mill fits (the held 2 mm one cuts 5 deep), but a 40 x 1 slitting saw on a spindle square to its walls cuts the walls and, fed through the plate, the flat bottom 10 from the edge, in two passes',
         edits=['(node 1 (prism 0 8 (region (path 0 0 (line 30 0) (line 30 30) (line 16 30) (line 16 20) (line 14 20) (line 14 30) (line 0 30)))) (intent create any 0 1 0))'],
         expect=[(r'make corner', 0), (r'plane (wall|floor) setup=\S+ depth=\S+ tool="slitting saw 40 x 1 \(DIN 1837, GARANT 175000\), 2 passes, cut <= 10\.25" status=pass$', 3)]),
    dict(name='mill_hub_keyway', process='mill', node=2, verdict='not-makeable', why='a DIN 6885-1 hub keyway through an 8 mm bore has two sharp inside corners along the bore; it is broached or slotted, not milled',
         edits=['(node 1 (prism 0 8 (region (path 0 0 (line 30 0) (line 30 30) (line 0 30)) (circle 15 15 4))) (intent create any 0 1 1))',
                '(node 2 (keyway 1 (face 1 n1.c1.wall.0.0) +y through) (intent remove any any 1 1))'],
         expect=[(r'make corner edge=\d+ faces=\S+ at=\S+ along=\(0,0,[+-]?1\) why=sharp-inside-corner: .* status=fail$', 2)]),
    dict(name='mill_hinge_leaf_convex', process='mill', node=6, verdict='makeable', why='a hinge leaf with knuckle reliefs: the relief floors meet the leaf walls at convex edges, though each floor reaches past the wall planes around its knuckle',
         edits=['(node 1 (prism 0 40 (region (path -25 -1 (line -2.8284271247461903 -1) (arc 0 0 3 -2.8284271247461903 1 ccw) (line -25 1)) (circle 0 0 1.6))) (intent create any 0 1 1))', '(node 2 (cylinder 3.4 10.4) (intent create any 0 1 0))',
                '(node 3 (move 2 0 0 9.8 0) (intent same any any 1 0))', '(node 4 (move 2 0 0 29.8 0) (intent same any any 1 0))',
                '(node 5 (difference 1 3) (intent remove any any any any))', '(node 6 (difference 5 4) (intent remove any any any any))'],
         expect=[(r'make corner', 0)]),
    dict(name='mill_slit_saw', process='mill', node=3, verdict='makeable', why='a 1 mm clamp slit through a collar takes no end mill (the held 1 mm one cuts 3 deep) but a held 40 x 1 DIN 1837 slitting saw on a spindle square to the slit',
         edits=['(node 1 (prism 0 10.2 (region (circle 0 0 12) (circle 0 0 4))) (intent create any 0 1 1))', '(node 2 (box 10 1 12) (intent create any 0 1 0))', '(node 4 (move 2 3 -0.5 -1 0) (intent same any any 1 0))', '(node 3 (difference 1 4) (intent remove any any 1 0))'],
         expect=[(r'plane wall setup=\S+ depth=\S+ tool="slitting saw 40 x 1 \(DIN 1837, GARANT 175000\), 1 pass, cut <= 10\.25" status=pass$', 2)]),
    dict(name='mill_slit_too_thin', process='mill', node=3, verdict='not-analyzed', why='a 0.6 mm slit is thinner than every held slitting saw (1 and 2.5 mm)',
         edits=['(node 1 (prism 0 10.2 (region (circle 0 0 12) (circle 0 0 4))) (intent create any 0 1 1))', '(node 2 (box 10 0.6 12) (intent create any 0 1 0))', '(node 4 (move 2 3 -0.3 -1 0) (intent same any any 1 0))', '(node 3 (difference 1 4) (intent remove any any 1 0))'],
         expect=[(r'why=no-held-tool: .*no held slitting saw .*status=not-analyzed$', 2)]),
    dict(name='mill_slit_too_deep', process='mill', node=3, verdict='not-analyzed', why='a 1 mm slit 40 deep into a block from its side: the walls are sawn from the top (10 deep), but the flat end of the slit needs a 40 mm radial reach, past the deepest held saw cut (30.25)',
         edits=['(node 1 (box 80 20 10) (intent create any 0 1 0))', '(node 2 (box 41 1 12) (intent create any 0 1 0))', '(node 4 (move 2 40 9.5 -1 0) (intent same any any 1 0))', '(node 3 (difference 1 4) (intent remove any any 1 0))'],
         expect=[(r'^make face \S+ plane .*status=not-analyzed$', 1), (r'plane wall .*tool="slitting saw 40 x 1 .*status=pass$', 2)]),
    dict(name='mill_pocket_round', process='mill', node=2, verdict='makeable', why='the same pocket with R3 corners takes a 6 mm end mill',
         edits=['(node 1 (box 40 30 10) (intent create any 0 1 0))', '(node 2 (pocket 1 (face 1 0 top) 4 %s) (intent remove any any 1 0))' % RRECT],
         expect=[(r'cylinder inside-radius r=3 setup=\+z depth=4 tool="end mill 6 lc=13', 4), (r'make corner', 0)]),
    dict(name='mill_undercut', process='mill', node=4, verdict='not-makeable', why='a cavity that widens below its opening hides its cone and floor from all six setups',
         edits=['(node 1 (box 40 40 20) (intent create any 0 1 0))', '(node 2 (revolve (region (path 0 10 (line 8 10) (line 4 20.5) (line 0 20.5)))) (intent create any 0 1 0))',
                '(node 3 (move 2 20 20 0 0) (intent same any any 1 0))', '(node 4 (difference 1 3) (intent remove any any 1 0))'],
         expect=[(r'make face \S+ unreachable from every setup \(material covers part of the face from all six directions\) status=fail', 4)]),
    dict(name='mill_modelled_thread', process='mill', node=1001, verdict='not-analyzed', why='M3 through 10 mm needs the extra-long tap, which cuts non-ferrous metals only, and the part has no material',
         edits=[HEX, '(node 1001 (holes 1000 (face 1000 0 top) through (tapped M3 0 0 modelled)) (intent remove any any 1 1))'],
         expect=[(r'helicoid thread M3 through length=10 setup=[+-]z tool="tap M3 extra long rated 4xD through \(GARANT 131115, aluminium and non-ferrous N only\)" why=this tool is for non-ferrous metals only and this part has no material; bind one with \(material NODE GRADE\) status=not-analyzed', 4)]),
    dict(name='mill_modelled_thread_aluminium', process='mill', node=1001, verdict='makeable', why='the same thread in an aluminium grade is tapped with the extra-long tap',
         edits=[HEX, '(node 1001 (holes 1000 (face 1000 0 top) through (tapped M3 0 0 modelled)) (intent remove any any 1 1))', '(material 1001 AL2618-T61)'],
         expect=[(r'helicoid thread M3 through length=10 setup=[+-]z tool="tap M3 extra long rated 4xD through \(GARANT 131115, aluminium and non-ferrous N only\)" status=pass', 4)]),
    dict(name='mill_modelled_thread_steel', process='mill', node=1001, verdict='not-analyzed', why='the same thread in stainless steel has no held tap',
         edits=[HEX, '(node 1001 (holes 1000 (face 1000 0 top) through (tapped M3 0 0 modelled)) (intent remove any any 1 1))', '(material 1001 17-4PH-H1075)'],
         expect=[(r'helicoid thread M3 through length=10 setup=[+-]z tool="tap M3 extra long rated 4xD through \(GARANT 131115, aluminium and non-ferrous N only\)" why=this tool is for non-ferrous metals only and this part is 17-4PH-H1075 status=not-analyzed', 4)]),
    dict(name='lathe_stud', process='lathe', node=2, verdict='makeable', why='an M8 6g stud: faced ends, threads cut with a 1.25 insert',
         edits=['(node 1 (cylinder 3.975 16) (intent create any 0 1 0))', '(node 2 (xthread 1 (face 1 n1.c0.wall.0.0) M8 6g) (intent remove any any 1 0))'],
         expect=[(r'helicoid external-thread d=7\.95 pitch=1\.25 single-point threading tool="16ER 1\.25 ISO insert" status=pass', 4), (r'plane faced on the turning axis', 2)]),
    dict(name='lathe_ring_groove', process='lathe', node=2, verdict='makeable', why='a DIN 471 groove on an 8 mm shaft takes the 0.9 mm partial-profile insert, not a turning insert',
         edits=['(node 1 (revolve (region (path 0 0 (line 4 0) (line 4 20) (line 0 20)))) (intent create any 0 1 0))',
                '(node 2 (groove 1 (face 1 n1.c0.wall.1.0) (ring DIN471) 8) (intent remove any any 1 0))'],
         expect=[(r'^make face \S+ cylinder groove width=0\.9 tool="grooving insert m=0\.9 \(DIN 471 partial profile\)" status=pass', 2),
                 (r'plane groove wall cut with cylinder groove width=0\.9 tool="grooving insert m=0\.9', 4), (r'cylinder outside d=7\.6 turned', 0)]),
    dict(name='lathe_internal_groove', process='lathe', node=2, verdict='makeable',
         why='a DIN 472 groove in a 10 mm bore is 10.4 across, a jobber drill size, and must be cut with an internal grooving insert, never read as drilled',
         edits=['(node 1 (revolve (region (path 5 0 (line 15 0) (line 15 20) (line 5 20)))) (intent create any 0 1 1))',
                '(node 2 (groove 1 (face 1 n1.c0.wall.3.0) (ring DIN472) 5) (intent remove any any 1 1))'],
         expect=[(r'^make face \S+ cylinder internal groove d=10\.4 width=1\.1 from the [+-]axis end tool="internal grooving insert w=1 ap=0\.8 reach=20 \(GARANT 270314\), several plunges" status=pass', 2),
                 (r'plane groove wall cut with cylinder internal groove d=10\.4 width=1\.1', 4), (r'd=10\.4 depth=\S+ drilled', 0),
                 (r'cylinder bore d=10 depth=\S+ drilled on the turning axis tool="drill 10 jobber', 4)]),
    dict(name='lathe_blind_bore', process='lathe', node=1, verdict='makeable', why='a blind bore is reached from its open end only, so its depth is measured from that end; its flat floor is faced with a boring bar',
         edits=['(node 1 (revolve (region (path 0 0 (line 15 0) (line 15 20) (line 5 20) (line 5 8) (line 0 8)))) (intent create any 0 1 0))'],
         expect=[(r'cylinder bore d=10 depth=12 drilled on the turning axis tool="drill 10 jobber', 2),
                 (r'plane faced inside depth=12 from the [+-]axis end tool="boring bar 8 Dmin=10 overhang 12 <= 4xBD \(GARANT 260030 SCLCR 95; Sandvik\)" status=pass', 2)]),
    dict(name='lathe_face_groove', process='lathe', node=1, verdict='makeable',
         why='an O-ring groove in a flange face is an undercut for turning and boring; its floor and both walls take a face grooving tool, and the 61.5 bore takes a boring bar',
         edits=['(node 1 (revolve (region (path 30.75 0 (line 82.5 0) (line 82.5 18) (line 51 18) (line 51 20) (line 42.8 20) (line 42.8 17.3) (line 38 17.3) (line 38 20) (line 30.75 20)))) (intent create any 0 1 1))'],
         expect=[(r'plane floor d=76 to 85\.6 \(face groove\) from the [+-]axis end tool="face grooving tool w=4 D1/D2 67/100 depth 15 \(GARANT 273823\), several plunges" status=pass', 2),
                 (r'cylinder inside wall d=85\.6 \(face groove\) from the [+-]axis end tool="face grooving tool w=4 D1/D2 67/100 depth 15 \(GARANT 273823\)" status=pass', 2),
                 (r'cylinder outside wall d=76 \(face groove\) from the [+-]axis end tool="face grooving tool w=4 D1/D2 67/100 depth 15 \(GARANT 273823\)" status=pass', 2),
                 (r'cylinder bore d=61\.5 depth=20 bored from the [+-]axis end tool="boring bar 25 Dmin=27 overhang 20 <= 4xBD', 2),
                 (r'plane faced on the turning axis', 8), (r'cylinder outside d=76 turned', 0)]),
    dict(name='lathe_face_groove_narrow', process='lathe', node=1, verdict='not-analyzed', why='a 3 mm face groove is narrower than the held 4 mm face grooving tools',
         edits=['(node 1 (revolve (region (path 30.75 0 (line 82.5 0) (line 82.5 18) (line 51 18) (line 51 20) (line 41 20) (line 41 17.3) (line 38 17.3) (line 38 20) (line 30.75 20)))) (intent create any 0 1 1))'],
         expect=[(r'plane floor d=76 to 82 \(face groove\) from the [+-]axis end why=no held face grooving tool for diameters 76 to 82 at depth 2\.7 \(held: GARANT 273823 w 4, depth 15, D1/D2 26/41 to 90/130\) status=not-analyzed', 2),
                 (r'cylinder inside wall d=82 \(face groove\) why=undercut: no straight path from either end of the turning axis reaches it', 2),
                 (r'cylinder outside wall d=76 \(face groove\) why=undercut: no straight path from either end of the turning axis reaches it', 2)]),
    dict(name='lathe_dovetail', process='lathe', node=1, verdict='not-analyzed', why='an internal cone that widens away from its opening cannot be bored from either end',
         edits=['(node 1 (revolve (region (path 0 0 (line 15 0) (line 15 20) (line 4 20) (line 6 10) (line 0 10)))) (intent create any 0 1 0))'],
         expect=[(r'cone inside why=undercut: no straight path from either end of the turning axis reaches it', 2), (r'cone \S+ status=pass', 0)]),
    dict(name='lathe_bore_deep', process='lathe', node=1, verdict='not-analyzed', why='a 10.25 bore 40 deep needs the 8 mm bar, whose steel overhang limit is 32',
         edits=['(node 1 (revolve (region (path 5.125 0 (line 20 0) (line 20 40) (line 5.125 40)))) (intent create any 0 1 1))'],
         expect=[(r'cylinder bore d=10\.25 depth=40 bored from the [+-]axis end why=deeper than 4 x the diameter of the largest held boring bar that fits \(8 mm, 32\); carbide and damped bars are not held status=not-analyzed', 2)]),
    dict(name='lathe_bore_narrow', process='lathe', node=1, verdict='not-analyzed', why='a 6.25 bore is not a drill size and is narrower than the smallest held boring bar',
         edits=['(node 1 (revolve (region (path 3.125 0 (line 12 0) (line 12 20) (line 3.125 20)))) (intent create any 0 1 1))'],
         expect=[(r'cylinder bore d=6\.25 depth=20 bored from the [+-]axis end why=the opening \(d=6\.25\) is narrower than the smallest held boring bar\'s Dmin \(10\) status=not-analyzed', 2)]),
    dict(name='mill_deep_corner', process='mill', node=2, verdict='makeable', why='a 30 mm deep pocket with R3 corners takes a 6 mm long-reach end mill (reach 42) in axial steps',
         edits=['(node 1 (box 40 30 40) (intent create any 0 1 0))', '(node 2 (pocket 1 (face 1 0 top) 30 %s) (intent remove any any 1 0))' % RRECT],
         expect=[(r'cylinder inside-radius r=3 setup=\+z depth=30 tool="long-reach end mill 6 lc=13 reach=42 neck=5\.4 \(GARANT 205556, steel P M K\)" status=pass', 4),
                 (r'plane wall setup=\+z depth=30 tool="long-reach end mill 6 lc=13 reach=42', 4), (r'plane floor setup=\+z depth=30 tool="long-reach end mill 6 lc=13 reach=42', 1)]),
    dict(name='mill_too_deep', process='mill', node=2, verdict='not-analyzed', why='at 45 deep the R3 corners are past the 42 mm reach of every held end mill of 6 mm or less',
         edits=['(node 1 (box 40 30 50) (intent create any 0 1 0))', '(node 2 (pocket 1 (face 1 0 top) 45 %s) (intent remove any any 1 0))' % RRECT],
         expect=[(r'cylinder inside-radius r=3 setup=\+z depth=45 why=no-held-end-mill: none of diameter <= 6 cuts 45 deep \(held: DIN 6527 L, 1 to 20 mm, lc up to 38; long-reach 4 to 20 mm, reach up to 100\) status=not-analyzed', 4)]),
    dict(name='lathe_bush', process='lathe', node=1, verdict='makeable', why='a bush with an 8 mm bore drilled on the axis',
         edits=['(node 1 (revolve (region (path 4 0 (line 15 0) (line 15 20) (line 4 20)))) (intent create any 0 1 1))'],
         expect=[(r'cylinder bore d=8 depth=20 drilled on the turning axis tool="drill 8 jobber l2=75', 2), (r'cylinder outside d=30 turned', 2)]),
    dict(name='lathe_bush_bored', process='lathe', node=1, verdict='makeable', why='a 22 mm bore is not a held drill size; the 20 mm boring bar (Dmin 22) reaches 10 deep inside its 4 x 20 overhang',
         edits=['(node 1 (revolve (region (path 11 0 (line 20 0) (line 20 10) (line 11 10)))) (intent create any 0 1 1))'],
         expect=[(r'cylinder bore d=22 depth=10 bored from the [+-]axis end tool="boring bar 20 Dmin=22 overhang 10 <= 4xBD \(GARANT 260030 SCLCR 95; Sandvik\)" status=pass', 2)]),
    dict(name='lathe_cross_hole', process='lathe', node=4, verdict='makeable', why='a cross hole off the turning axis is drilled with live tooling',
         edits=['(node 1 (cylinder 6 10) (intent create any 0 1 0))', '(node 2 (cylinder 2 20) (intent create any 0 1 0))',
                '(node 3 (move 2 -10 0 5 5) (intent same any any 1 0))', '(node 4 (difference 1 3) (intent remove any any 1 1))'],
         expect=[(r'secondary \(live tooling\) cylinder hole d=4 setup=[+-]x depth=\S+ tool="drill 4 jobber l2=43', 1)]),
    dict(name='fdm_box', process='fdm', node=1, verdict='makeable', why='a block prints flat with no support',
         edits=['(node 1 (box 20 20 10) (intent create any 0 1 0))'],
         expect=[(r'make orientation up=\+z support-area=0\b', 1), (r'best orientation up=\+z support-area=0 \(no support\)', 1)]),
    dict(name='fdm_mushroom', process='fdm', node=4, verdict='makeable', why='a cap on a stem overhangs when stood on the stem and prints clean upside down',
         edits=['(node 1 (cylinder 3 10) (intent create any 0 1 0))', '(node 2 (cylinder 10 5) (intent create any 0 1 0))',
                '(node 3 (move 2 0 0 10 0) (intent same any any 1 0))', '(node 4 (union 1 3) (intent add any any 1 0))'],
         expect=[(r'make orientation up=\+z support-area=2\d\d\.\d+', 1), (r'best orientation up=-z support-area=0 \(no support\)', 1)]),
    dict(name='fdm_thin_wall', process='fdm', node=1, verdict='not-makeable', why='a 0.6 mm sheet is under the 0.8 mm FDM wall',
         edits=['(node 1 (box 20 20 0.6) (intent create any 0 1 0))'],
         expect=[(r'make wall min-wall \[0\.59\d*, 0\.6\d*\] certified limit=0\.8 status=fail', 1)]),
    dict(name='sla_thin_wall', process='sla', node=1, verdict='makeable', why='the same sheet clears the 0.5 mm SLA wall',
         edits=['(node 1 (box 20 20 0.6) (intent create any 0 1 0))'],
         expect=[(r'make wall min-wall \[0\.59\d*, 0\.6\d*\] certified limit=0\.5 status=pass', 1)]),
    dict(name='sla_sealed', process='sla', node=4, verdict='not-makeable', why='a sealed cavity traps liquid resin',
         edits=HOLLOW(30, 20, 10), expect=[(r'make cavity sealed=1 why=trapped-resin.* status=fail', 1)]),
    dict(name='fdm_sealed', process='fdm', node=4, verdict='not-analyzed', why='a sealed cavity wide enough to need support cannot be cleared',
         edits=HOLLOW(30, 20, 10), expect=[(r'make cavity sealed=1 why=trapped-support.* status=not-analyzed', 1)]),
    dict(name='fdm_sealed_small', process='fdm', node=4, verdict='makeable', why='a sealed cavity narrow enough to bridge prints without support',
         edits=HOLLOW(4, 4, 4), expect=[(r'make cavity sealed=1 status=pass', 1)]),
    dict(name='sla_drained', process='sla', node=7, verdict='makeable', why='the same cavity with a drain hole is open, so nothing is trapped',
         edits=HOLLOW(30, 20, 10) + ['(node 5 (cylinder 2 20) (intent create any any any any))', '(node 6 (move 5 30 20 -5) (intent same any any any any))', '(node 7 (difference 4 6) (intent remove any any any any))'],
         expect=[(r'make cavity', 0)]),
]


def kernel(design, *args, timeout=600):
    t0 = time.time()
    p = subprocess.run([BIN, design, *args], capture_output=True, text=True, timeout=timeout)
    return p.stdout + p.stderr, round(time.time() - t0, 3)


def run_case(c):
    wd = os.path.join(WORK, c['name'])
    os.makedirs(wd, exist_ok=True)
    d = os.path.join(wd, 'part.bcd')
    if os.path.exists(d):
        os.remove(d)
    kernel(d, 'new')
    ap, ta = kernel(d, 'apply', *c['edits'])
    rec = dict(case=c['name'], process=c['process'], node=c['node'], why=c['why'], apply_s=ta, committed=bool(re.search(r'^committed', ap, re.M)))
    checks = [('design committed', rec['committed'])]
    if rec['committed']:
        out, tm = kernel(d, 'make', str(c['node']), c['process'])
        rec.update(make_s=tm, out=out.strip())
        m = re.search(r'^verdict (\S+) status=(\S+)', out, re.M)
        rec['verdict'] = m.group(1) if m else None
        checks.append(('verdict %s' % c['verdict'], rec['verdict'] == c['verdict']))
        checks.append(('every face line ends in a status', all(re.search(r' status=(pass|fail|not-analyzed)$', ln) for ln in out.splitlines() if ln.startswith('make face') or ln.startswith('make corner'))))
        checks.append(('summary line present', bool(re.search(r'^make node %d: ' % c['node'], out, re.M))))
        checks.append(('make within the 5 s edit budget', tm <= 5.0))
        for pat, n in c['expect']:
            k = len(re.findall(pat, out, re.M))
            checks.append(('%d line(s) match %s (found %d)' % (n, pat, k), k == n))
    rec['checks'] = [dict(name=n, ok=bool(v)) for n, v in checks]
    rec['pass'] = all(v for _, v in checks)
    return rec


def main():
    names = sys.argv[1:]
    recs = []
    for c in CASES:
        if names and c['name'] not in names:
            continue
        r = run_case(c)
        recs.append(r)
        print('%-4s %6.2f s  %-22s %s' % ('pass' if r['pass'] else 'fail', r.get('make_s', 0.0), c['name'], r.get('verdict')), flush=True)
        for ch in r['checks']:
            if not ch['ok']:
                print('       fail: ' + ch['name'], flush=True)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(dict(binary=BIN, cases=recs, passed=sum(r['pass'] for r in recs), total=len(recs)), open(OUT, 'w'), indent=1)
    print('%d/%d pass -> %s' % (sum(r['pass'] for r in recs), len(recs), OUT))
    return 0 if all(r['pass'] for r in recs) else 1


if __name__ == '__main__':
    sys.exit(main())
