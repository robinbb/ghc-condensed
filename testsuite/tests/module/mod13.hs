-- !!! Omitted member from export list
module M(C(m1,m3)) where
class C a where
  m1 :: a
  m2, m3 :: a

-- m2 stays unexported; this instance uses it (an unused name is an error here).
instance C () where
  m1 = ()
  m2 = m2
  m3 = ()
