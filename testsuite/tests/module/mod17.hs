-- !!! Testing non-member function in explicit class export list
module M(C(m1,m2,m3,Left)) where
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a where
  m1 :: a
  m2, m3 :: a
