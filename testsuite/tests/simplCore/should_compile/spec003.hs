{-# OPTIONS_GHC -Wno-redundant-constraints #-}

-- #1402
-- Broke the specialiser

module ShouldCompile where

import Prelude

newtype Gen a = MkGen{ unGen :: Int -> a }

choose :: Eq a => a -> Gen a
choose n = MkGen (\_ -> n)

oneof = choose (1::Int)
