-- Nasty test for type signatures
-- In both groups of declarations below, the type variables 'a' and 'b'
-- end up being unified together.

module ShouldCompile where

  import Prelude  -- prelude-imports: no dump; list the names by hand
  import qualified Data.List.NonEmpty as NE

-------------
  x :: a
  x = z `asTypeOf` y

  y :: b
  y = z

  z = x
-------------
  p :: [a]
  q :: b
  (p,q,r) = ([q,r], r, maybe (error "head: empty list") NE.head (NE.nonEmpty p))

-------------
  t :: a
  u :: b
  (t,u,v) = (v,v,t)
