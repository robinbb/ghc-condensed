{-# LANGUAGE PartialTypeSignatures #-}
module HigherRank2 where

import Prelude

foo :: (forall a. [a] -> [a]) -> (_, _ _)
foo x = (x [True, False], x ['a', 'b'])
