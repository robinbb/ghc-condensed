{-# LANGUAGE MagicHash, BangPatterns #-}

-- Killed GHC 6.3 HEAD

module Bug where
import Prelude
import GHC.Base

foo _ = let !(I# _x#) = 7 * 7 in "Forty-Two"