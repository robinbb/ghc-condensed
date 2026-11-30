-- test representation and splicing of left-parenthesised right infix operators

module TH_spliceExpr1
where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import Prelude (Num((+)))

import Language.Haskell.TH

foo :: Int
foo = $( [| ((+) $ 2) $ 2 |] )

