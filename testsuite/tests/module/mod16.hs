-- !!! Correct abstract class export
module M(C) where
class C a where
  m1 :: a
  m2, m3 :: a

-- the methods stay unexported; this instance uses them (an unused name is an error here).
instance C () where
  m1 = m2
  m2 = m3
  m3 = m1
