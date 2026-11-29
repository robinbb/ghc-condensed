-- !!! Duplicate derived instance
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a
data T = K deriving (C)
