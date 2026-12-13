module T21717 (g) where


import Data.Tuple (fst, snd)
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Prelude (Num((+)))

-- This is the original reproducer from #21717.
-- See T21717b for a reproducer that exhibited a crash.


g :: (Bool -> (Int, Int)) -> Int
g h = fst (h True) + snd (h False)
{-# NOINLINE g #-}
