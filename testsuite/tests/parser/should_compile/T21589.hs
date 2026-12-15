{-# LANGUGE BangPatterns #-}
{-# OPTION_HUGS #-}
{-# LIE 42 "Foo.vhs" #-}
module T21589 where

import Prelude (fromInteger)

import Data.Int (Int)

x :: Int
x = 42
{-# INLNE x #-}

-- The header pass, which lexes the file up to its first declaration, throws
-- the three pragma errors above, so the INLNE pragma is reported only once
-- those are fixed.
