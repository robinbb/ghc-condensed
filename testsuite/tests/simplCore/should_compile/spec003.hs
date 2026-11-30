{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

-- #1402
-- Broke the specialiser

module ShouldCompile where

import Prelude (fromInteger)

import Data.Eq (Eq)
import Data.Int (Int)

newtype Gen a = MkGen{ unGen :: Int -> a }

choose :: Eq a => a -> Gen a
choose n = MkGen (\r -> n)

oneof = choose (1::Int)
