-- !!! Instances of superclasses exist
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = T Int
instance Ord T where
  compare = error "compare: not implemented"
