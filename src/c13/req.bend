import Base

def cap_max() -> U64:
  281474976710655u64

def over_ids(ids: List<&2, U64>, +cap: Nat) -> Bool:
  match ids:
    case []: False{}
    case _ <> t:
      match cap:
        case 0n: True{}
        case 1n+j: over_ids(t, j)

type Dec is Data:
  D_go{}
  D_cancel{}
  D_over{}

def dec_of(cancelled: Bool, +over: Bool) -> Dec:
  match cancelled:
    case True{}: D_cancel{}
    case False{}:
      match over:
        case True{}: D_over{}
        case False{}: D_go{}

type Fl is Data:
  Fl{ cap: U64, cancel: Bool, verb: String, rest: List<&2, String>, err: String }

def is_dash(+h: Char) -> Bool:
  match h:
    case Chr{+c}: U32.is_eq(c, 45)

def is_flag(+s: String) -> Bool:
  match s:
    case SNil{}: False{}
    case SCon{+h, t}:
      match t:
        case SNil{}: False{}
        case SCon{+h2, _}: Bool.and(is_dash(h), is_dash(h2))

def read_ok(m: Maybe<&2, U64>) -> Bool:
  match m:
    case None{}: False{}
    case Some{n}: True{}

def read_n(m: Maybe<&2, U64>) -> U64:
  match m:
    case None{}: 0u64
    case Some{n}: n

def parse_go_zz(tokens: List<&2, String>, done: Bool, acc: Fl, +cap: U64, +cancel: Bool) -> Fl:
  match tokens:
    case []:
      match done:
        case True{}: acc
        case False{}: Fl{cap, cancel, "", [], ""}
    case "--max-nodes" <> []:
      match done:
        case True{}: acc
        case False{}: Fl{cap, cancel, "", [], "bad-max-nodes"}
    case "--max-nodes" <> (+v <> u):
      match done:
        case True{}: acc
        case False{}:
          +m = U64.read(v)
          +ok = read_ok(m)
          parse_go_zz(u, Bool.not(ok), Bool.pick(Fl, ok, acc, Fl{cap, cancel, "", [], "bad-max-nodes " ++ v}),
            Bool.pick(U64, ok, U64.min(read_n(m), cap_max()), cap), cancel)
    case "--cancelled" <> t:
      match done:
        case True{}: acc
        case False{}: parse_go_zz(t, False{}, acc, cap, True{})
    case +w <> t:
      match done:
        case True{}: acc
        case False{}:
          Bool.pick(Fl, is_flag(w), Fl{cap, cancel, "", [], "unknown-flag " ++ w}, Fl{cap, cancel, w, t, ""})

def parse_go(tokens: List<&2, String>, +cap: U64, +cancel: Bool) -> Fl:
  parse_go_zz(tokens, False{}, Fl{cap, cancel, "", [], ""}, cap, cancel)

def parse(tokens: List<&2, String>) -> Fl:
  parse_go(tokens, cap_max(), False{})
