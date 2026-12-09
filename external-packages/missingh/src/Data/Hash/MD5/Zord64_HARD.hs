{-# LANGUAGE Safe #-}

{-# OPTIONS_HADDOCK hide #-}
{-# OPTIONS_GHC -fno-warn-name-shadowing #-}

-- | Obsolete legacy module
module Data.Hash.MD5.Zord64_HARD (Zord64) where

import Prelude (negate)

import Data.Bool (otherwise)
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<), (>)))
import Data.Bounded (Bounded)
import Data.Enum (Enum(toEnum, fromEnum))
import Text.Read (Read(readsPrec))
import Text.Show (Show(showsPrec))
import Prelude (Integer, Integral(quotRem, toInteger),
                Num(fromInteger, (*), (+), (-), abs, signum), Real(toRational), error)

import safe Data.Bits ( Bits(complement, (.&.), (.|.), shift, xor, rotate, bitSizeMaybe, isSigned, testBit, bit, popCount) )
import safe Data.Word ( Word32 )

data Zord64 = W64 {lo,hi::Word32} deriving (Eq, Ord, Bounded)

w64ToInteger :: Zord64 -> Integer
w64ToInteger W64{lo=lo,hi=hi} = toInteger lo + 0x100000000 * toInteger hi

integerToW64 :: Integer -> Zord64
integerToW64 x = case x `quotRem` 0x100000000 of
                 (h,l) -> W64{lo=fromInteger l, hi=fromInteger h}

instance Show Zord64 where
  showsPrec = error "showsPrec: not implemented"

instance Read Zord64 where
  readsPrec = error "readsPrec: not implemented"

instance Num Zord64 where
 W64{lo=lo_a,hi=hi_a} + W64{lo=lo_b,hi=hi_b} = W64{lo=lo', hi=hi'}
  where lo' = lo_a + lo_b
        hi' = hi_a + hi_b + if lo' < lo_a then 1 else 0
 W64{lo=lo_a,hi=hi_a} - W64{lo=lo_b,hi=hi_b} = W64{lo=lo', hi=hi'}
  where lo' = lo_a - lo_b
        hi' = hi_a - hi_b + if lo' > lo_a then 1 else 0
 fromInteger = integerToW64
 (*) = error "*: not implemented"
 abs = error "abs: not implemented"
 signum = error "signum: not implemented"

instance Bits Zord64 where
 W64{lo=lo_a,hi=hi_a} .&. W64{lo=lo_b,hi=hi_b} = W64{lo=lo', hi=hi'}
  where lo' = lo_a .&. lo_b
        hi' = hi_a .&. hi_b
 W64{lo=lo_a,hi=hi_a} .|. W64{lo=lo_b,hi=hi_b} = W64{lo=lo', hi=hi'}
  where lo' = lo_a .|. lo_b
        hi' = hi_a .|. hi_b
 shift w@W64{lo=lo,hi=hi} x
  | x == 0 = w
  | x > 63 = W64{lo=0,hi=0}
  | x > 31 = W64{lo = 0, hi = shift lo (x-32)}
  | x > 0 = W64{lo = shift lo x, hi = shift hi x .|. shift lo (x-32)}
  | x < -63 = W64{lo=0,hi=0}
  | x < -31 = W64{lo = shift hi (x+32), hi = 0}
  | x < 0 = W64{lo = shift lo x .|. shift hi (x+32), hi = shift hi x}
  | otherwise = error "impossible"
 complement W64{lo=lo,hi=hi} = W64{lo=complement lo,hi=complement hi}
 xor = error "xor: not implemented"
 rotate = error "rotate: not implemented"
 bitSizeMaybe = error "bitSizeMaybe: not implemented"
 isSigned = error "isSigned: not implemented"
 testBit = error "testBit: not implemented"
 bit = error "bit: not implemented"
 popCount = error "popCount: not implemented"

instance Integral Zord64 where
 toInteger = w64ToInteger
 quotRem = error "quotRem: not implemented"

instance Real Zord64 where
  toRational = error "toRational: not implemented"
instance Enum Zord64 where
  toEnum = error "toEnum: not implemented"
  fromEnum = error "fromEnum: not implemented"

