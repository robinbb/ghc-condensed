{-# LANGUAGE LinearTypes, NoModifiers #-}

module LinearLet10 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

-- Test for well-kindedness of multiplicity annotations
f :: a -> a
f x = let %Int y = x in y
