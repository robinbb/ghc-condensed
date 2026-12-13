-- !!! non-ambiguous re-exportation.
module M (module Prelude) where
import Prelude
id x = x;

-- id stays unexported; this instance uses it (an unused name is an error here).
data T = T
instance Eq T where
  T == T = M.id True
