-- !!! Omitted constructor from export list
module M(T(K1)) where
import Data.Bool (Bool(True, False))
import Data.Eq (Eq((==)))
data T = K1|K2

-- K2 stays unexported; this instance uses it (an unused name is an error here).
instance Eq T where
  K1 == K1 = True
  K2 == K2 = True
  _ == _ = False
