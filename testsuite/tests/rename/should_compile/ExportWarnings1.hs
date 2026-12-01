-- Case for explicit mentions of imports
module ExportWarnings1 () where

import ExportWarnings_aux (x, S(S1))
import ExportWarnings_base (x, T(T1), V, B)
-- an unused import is an error: every imported name is used once
_uses = (ExportWarnings_aux.x, ExportWarnings_base.x, S1, T1)
_v :: V -> B -> ()
_v _ _ = ()
