{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE UnboxedSums #-}


module ManyUbxSums_Addr where

import Data.Eq (Eq((==)))
import Data.Bounded (Bounded(maxBound, minBound))
import Prelude (Num(fromInteger, (+), (*), abs, signum, negate), fromIntegral)
import Prelude (error)

import GHC.Exts
-- import GHC.Word
-- import GHC.Int
--import GHC.Utils.Misc

data Addr = Addr Addr#

instance Eq Addr where
    (Addr x) == (Addr y) = case (eqAddr# x y) of
      1# -> True
      0# -> False
      _ -> error "unexpected: unexpected value"

instance Num Addr where
  fromInteger x = case fromIntegral x of I# x1 -> Addr (int2Addr# x1)
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  negate = error "negate: not implemented"

instance Bounded Addr where
  maxBound = fromIntegral (maxBound :: Word)
  minBound = 0
