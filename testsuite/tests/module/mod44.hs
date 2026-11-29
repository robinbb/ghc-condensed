-- !!! Repeated instance decl
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = T Int
instance Eq T
instance Eq T
