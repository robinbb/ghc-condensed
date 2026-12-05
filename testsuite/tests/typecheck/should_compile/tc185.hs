{-# LANGUAGE MagicHash, BangPatterns #-}

-- Killed GHC 6.3 HEAD

module Bug where
import Prelude (fromInteger)
import Prelude (Num((*)))
import GHC.Base

foo v = let !(I# _x#) = 7 * 7 in "Forty-Two"