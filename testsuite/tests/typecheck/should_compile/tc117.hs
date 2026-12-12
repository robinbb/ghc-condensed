{-# LANGUAGE FunctionalDependencies,
             UndecidableInstances #-}
-- UndecidableInstances now needed because the Coverage Condition fails

-- !!! Functional dependencies
-- This one gave another fail in tcReadMutVar

module M1 where

import Data.Function (id, (.))
import Data.Int (Int)
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

class HasFoo a foo | a -> foo where
    foo :: a -> foo
instance HasFoo Int Int where
    foo = id

instance HasFoo a b => HasFoo [a] b where
    foo = foo . (maybe (error "head: empty list") NE.head . NE.nonEmpty)

test:: [[Int]] -> Int
test = foo
