
{-# OPTIONS_GHC -Wall #-}
{-# OPTIONS_GHC -Werror #-}

-- #3261

module Foo where

import Prelude (fromRational)

import Data.Int (Int)
import Prelude (RealFrac(ceiling))

foo :: Int
foo = ceiling 6.3

