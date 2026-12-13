import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c06/iv.bend as I
import ./ivx.bend as X
import ./rb.bend as R

type Bq is Data:
  Bq{ x: List<&2, List<&2, I.I>>, y: List<&2, List<&2, I.I>>, z: List<&2, List<&2, I.I>> }

def pl4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point) -> List<&2, V.Point>:
  [a, b, c, d]

def bq_rows(+r0: List<&2, V.Point>, +r1: List<&2, V.Point>, +r2: List<&2, V.Point>, +r3: List<&2, V.Point>) -> Bq:
  Bq{[R.pts_x(r0), R.pts_x(r1), R.pts_x(r2), R.pts_x(r3)], [R.pts_y(r0), R.pts_y(r1), R.pts_y(r2), R.pts_y(r3)],
    [R.pts_z(r0), R.pts_z(r1), R.pts_z(r2), R.pts_z(r3)]}

def bq_of(b: G.BezP) -> Bq:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = b
  bq_rows(pl4(p00, p01, p02, p03), pl4(p10, p11, p12, p13), pl4(p20, p21, p22, p23), pl4(p30, p31, p32, p33))

def heads(rs: List<&2, List<&2, I.I>>) -> List<&2, I.I>:
  match rs:
    case []: []
    case r <> t:
      match r:
        case []: heads(t)
        case x <> u: x <> heads(t)

def tails(rs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match rs:
    case []: []
    case r <> t:
      match r:
        case []: tails(t)
        case x <> u: u <> tails(t)

def transp(n: Nat, +rs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: []
    case 1n+m: heads(rs) <> transp(m, tails(rs))

def rows_rs(rs: List<&2, List<&2, I.I>>, +t: I.I) -> List<&2, List<&2, I.I>>:
  match rs:
    case []: []
    case r <> u: R.rs(r, t) <> rows_rs(u, t)

def rows_hodo(rs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match rs:
    case []: []
    case r <> u: R.hodo(r) <> rows_hodo(u)

def hull2(rs: List<&2, List<&2, I.I>>) -> I.I:
  match rs:
    case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
    case r <> u: I.ihull(R.hull(r), hull2(u))

def sub_rs(+rs: List<&2, List<&2, I.I>>, +u: I.I, +v: I.I) -> List<&2, List<&2, I.I>>:
  rows_rs(transp(4n, rows_rs(rs, u)), v)

def i_nil() -> I.I:
  I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}

def ih4(+a: I.I, +b: I.I, +c: I.I, +d: I.I) -> I.I:
  I.ihull(a, I.ihull(b, I.ihull(c, I.ihull(d, i_nil()))))

def ih3(+a: I.I, +b: I.I, +c: I.I) -> I.I:
  I.ihull(a, I.ihull(b, I.ihull(c, i_nil())))

def c4_v(a: List<&2, I.I>, b: List<&2, I.I>, c: List<&2, I.I>, d: List<&2, I.I>, +v: I.I) -> I.I:
  match a:
    case [a0, a1, a2, a3]:
      match b:
        case [b0, b1, b2, b3]:
          match c:
            case [c0, c1, c2, c3]:
              match d:
                case [d0, d1, d2, d3]:
                  ih4(R.hull(R.rs([a0, b0, c0, d0], v)), R.hull(R.rs([a1, b1, c1, d1], v)), R.hull(R.rs([a2, b2, c2, d2], v)), R.hull(R.rs([a3, b3, c3, d3], v)))
                case _: i_nil()
            case _: i_nil()
        case _: i_nil()
    case _: i_nil()

def c3_v(a: List<&2, I.I>, b: List<&2, I.I>, c: List<&2, I.I>, d: List<&2, I.I>, +v: I.I) -> I.I:
  match a:
    case [a0, a1, a2]:
      match b:
        case [b0, b1, b2]:
          match c:
            case [c0, c1, c2]:
              match d:
                case [d0, d1, d2]:
                  ih3(R.hull(R.rs([a0, b0, c0, d0], v)), R.hull(R.rs([a1, b1, c1, d1], v)), R.hull(R.rs([a2, b2, c2, d2], v)))
                case _: i_nil()
            case _: i_nil()
        case _: i_nil()
    case _: i_nil()

def c4_hv(a: List<&2, I.I>, b: List<&2, I.I>, c: List<&2, I.I>, d: List<&2, I.I>, +v: I.I) -> I.I:
  match a:
    case [a0, a1, a2, a3]:
      match b:
        case [b0, b1, b2, b3]:
          match c:
            case [c0, c1, c2, c3]:
              match d:
                case [d0, d1, d2, d3]:
                  ih4(R.hull(R.rs(R.hodo([a0, b0, c0, d0]), v)), R.hull(R.rs(R.hodo([a1, b1, c1, d1]), v)), R.hull(R.rs(R.hodo([a2, b2, c2, d2]), v)), R.hull(R.rs(R.hodo([a3, b3, c3, d3]), v)))
                case _: i_nil()
            case _: i_nil()
        case _: i_nil()
    case _: i_nil()

def c_box(+rs: List<&2, List<&2, I.I>>, +u: I.I, +v: I.I) -> I.I:
  match rs:
    case [r0, r1, r2, r3]: c4_v(R.rs(r0, u), R.rs(r1, u), R.rs(r2, u), R.rs(r3, u), v)
    case _: hull2(sub_rs(rs, u, v))

def c_du(+rs: List<&2, List<&2, I.I>>, +u: I.I, +v: I.I) -> I.I:
  match rs:
    case [r0, r1, r2, r3]: c3_v(R.rs(R.hodo(r0), u), R.rs(R.hodo(r1), u), R.rs(R.hodo(r2), u), R.rs(R.hodo(r3), u), v)
    case _: hull2(rows_rs(transp(3n, rows_rs(rows_hodo(rs), u)), v))

def c_dv(+rs: List<&2, List<&2, I.I>>, +u: I.I, +v: I.I) -> I.I:
  match rs:
    case [r0, r1, r2, r3]: c4_hv(R.rs(r0, u), R.rs(r1, u), R.rs(r2, u), R.rs(r3, u), v)
    case _: hull2(rows_rs(rows_hodo(transp(4n, rows_rs(rs, u))), v))

def bq_box(q: Bq, +u: I.I, +v: I.I) -> List<&2, I.I>:
  Bq{x, y, z} = q
  [c_box(x, u, v), c_box(y, u, v), c_box(z, u, v)]

def bq_du(q: Bq, +u: I.I, +v: I.I) -> List<&2, I.I>:
  Bq{x, y, z} = q
  [c_du(x, u, v), c_du(y, u, v), c_du(z, u, v)]

def bq_dv(q: Bq, +u: I.I, +v: I.I) -> List<&2, I.I>:
  Bq{x, y, z} = q
  [c_dv(x, u, v), c_dv(y, u, v), c_dv(z, u, v)]
