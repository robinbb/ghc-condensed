{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

-- !!! Monomorphism restriction

module ShouldCompile where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Eq (Eq)
import Data.Int (Int)

foo :: Eq a => a -> b -> b
foo x y = y

-- Expect test2 :: forall b. b->b
-- despite the monomorphism restriction
poly = foo (3::Int)

-- Check that test2 is polymorphic
test = (poly True, poly 'c')
