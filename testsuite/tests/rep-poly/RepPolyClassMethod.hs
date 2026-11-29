

module RepPolyClassMethod where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

type C :: forall rep. TYPE rep -> Constraint
class C a where
  methC :: a
