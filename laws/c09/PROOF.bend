import Base
import ../../src/c01/types.bend as V
import ../../src/c04/types.bend as Ty
import ../../src/c06/build.bend as BD
import ../../src/c09/feat.bend as F9
import ../../src/c09/edge.bend as ED
import ./LAWS.bend as Laws

def Laws.frustum_closed_solid(fr):
  match fr:
    case F9.FR{x0, y0, x1, y1, u0, v0, u1, v1, z, nd}:
      {==}

def Laws.fillet_closed_solid(fm):
  match fm:
    case F9.FM{x, y, z, r, nd}:
      {==}

def Laws.var_fillet10_closed_solid(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, c0b, c0a, c1b, c1a, nd):
  match p0:
    case V.Pt{x0, y0, z0}:
      match p1:
        case V.Pt{x1, y1, z1}:
          match p2:
            case V.Pt{x2, y2, z2}:
              match p3:
                case V.Pt{x3, y3, z3}:
                  match p4:
                    case V.Pt{x4, y4, z4}:
                      match p5:
                        case V.Pt{x5, y5, z5}:
                          match p6:
                            case V.Pt{x6, y6, z6}:
                              match p7:
                                case V.Pt{x7, y7, z7}:
                                  match p8:
                                    case V.Pt{x8, y8, z8}:
                                      match p9:
                                        case V.Pt{x9, y9, z9}:
                                          {==}

def Laws.var_fillet8_closed_solid(v0, v1, v2, v3, v4, v5, v6, v7, ca0, cb0, ca1, cb1, nd):
  match v0:
    case V.Pt{x0, y0, z0}:
      match v1:
        case V.Pt{x1, y1, z1}:
          match v2:
            case V.Pt{x2, y2, z2}:
              match v3:
                case V.Pt{x3, y3, z3}:
                  match v4:
                    case V.Pt{x4, y4, z4}:
                      match v5:
                        case V.Pt{x5, y5, z5}:
                          match v6:
                            case V.Pt{x6, y6, z6}:
                              match v7:
                                case V.Pt{x7, y7, z7}:
                                  {==}

def Laws.ef2_add_counts(f0, f1):
  {==}

def Laws.einfo_err_code(c):
  {==}
