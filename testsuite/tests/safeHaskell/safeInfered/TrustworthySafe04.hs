{-# LANGUAGE Trustworthy #-}
{-# OPTIONS_GHC -W -Wno-trustworthy-safe #-}

-- | This module is marked trustworthy but should be inferable as -XSafe.
-- Warning enabled through `-W` but then disabled with `-fno-warn...`.
module TrustworthySafe04 where

import Prelude (fromInteger)

import Data.Int (Int)

g :: Int
g = 1

