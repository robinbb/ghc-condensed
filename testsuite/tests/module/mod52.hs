-- !!! Duplicate derived instance
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = C deriving (Eq)
instance Eq T
