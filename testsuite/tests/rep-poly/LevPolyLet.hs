
module LevPolyLet
  ( example
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

-- This should be rejected because of the let binding.
example :: forall (v :: Levity) (a :: TYPE ('BoxedRep v)).
     (Int -> a)
  -> Bool
example f =
  let _x = f 42
   in undefined
