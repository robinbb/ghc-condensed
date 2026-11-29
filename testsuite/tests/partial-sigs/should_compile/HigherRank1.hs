{-# LANGUAGE PartialTypeSignatures #-}
module HigherRank1 where

import Data.Bool (Bool(False, True))

foo :: (forall a. [a] -> [a]) -> _
foo x = (x [True, False], x ['a', 'b'])
