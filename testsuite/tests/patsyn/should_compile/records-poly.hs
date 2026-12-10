{-# LANGUAGE PatternSynonyms #-}
module PolyPat where

import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)

-- Testing whether type changing updates work correctly.

pattern MyTuple :: a -> b -> (a, b)
pattern MyTuple{mfst, msnd} = (mfst, msnd)


expr1 :: (Int, String) -> (Int, Int)
expr1 a = a { msnd = 2}

expr3 a = a { msnd = 2}

expr2 :: (a, b) -> a
expr2 a = mfst a

-- MyTuple covers every pair; the pragma says so, since a record update
-- that may fail is an error in this compiler
{-# COMPLETE MyTuple #-}
