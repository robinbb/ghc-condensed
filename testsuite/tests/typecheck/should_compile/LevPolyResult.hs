
module LevPolyResult (example) where

import Prelude (fromInteger)

import GHC.Exts

example :: forall (v :: Levity) (a :: TYPE ('BoxedRep v)). (Int -> a) -> a
example f = f 42
