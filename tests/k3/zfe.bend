import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/c07/sol.bend as SO
import ../../src/k3/mesh.bend as K

law read_go:
  for m: File & Result<&1, &1, (U32 & String), String>
  IO(String)

def read_go(m):
  (f, r) = m
  do IO<String>:
    data : String <- IO.pass(String, r)
    x : Unit <- File.close(f)
    return data

law size_go:
  for m: File & Result<&1, &1, (U32 & String), U32>
  IO(String)

def size_go(m):
  (f, r) = m
  do IO<String>:
    n : U32 <- IO.pass(U32, r)
    d : File & Result<&1, &1, (U32 & String), String> <- File.read(f, U32.add(n, 1))
    read_go(d)

law read_file:
  for path: String
  IO(String)

def read_file(path):
  do IO<String>:
    f : File <- IO.try(File, File.open(path, "r"))
    m : File & Result<&1, &1, (U32 & String), U32> <- File.size(f)
    size_go(m)

def f_or_nan(m: Maybe<&2, F64>) -> F64:
  match m:
    case None{}: F64.nan()
    case Some{v}: v

def tr_s(+t: K.TR, +h: F64) -> String:
  K.TR{+ok, +tm, w} = t
  K.TM{+ts, ps, +nn, +nb, +nf, +dv, nl} = tm
  "h=" ++ F64.show(h) ++ " ok=" ++ Bool.pick(String, ok, "1", "0") ++ " nodes=" ++ Nat.show(nn) ++ " t10=" ++ Nat.show(List.length(&2, K.T10, ts)) ++
    " bedges=" ++ Nat.show(nb) ++ " projfail=" ++ Nat.show(nf) ++ " maxmove=" ++ F64.show(dv) ++ "\n"

def run(+src: String, +nd: U64, +h: F64) -> String:
  +cs = M.ev_part(S.part_of(S.ps_xs(S.parse(src))), [])
  tr_s(K.tm_of(SO.fds_of(M.bd_brep(M.nr_body(M.ce_r(M.ce_find(cs, nd))))), h), h)

def go(+xs: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(S.arg_at(xs, 1n))
    IO.print(run(src, S.u64_of(S.Sx_a{S.arg_at(xs, 2n)}), f_or_nan(S.dec(S.arg_at(xs, 3n)))))

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    go(S.args_l(args))
