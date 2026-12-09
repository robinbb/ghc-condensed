{-# LANGUAGE LexicalNegation #-}

import Control.Monad ((>>))
import Data.Ratio (Rational)
import Text.Show (Show)
import System.IO (print)
import Prelude (Fractional(fromRational, recip), Integer,
                Num(fromInteger, negate, (-), (+), (*), abs, signum))
import Prelude (error)
data FreeNum
  = FromInteger Integer
  | FromRational Rational
  | Negate FreeNum
  | FreeNum `Subtract` FreeNum
  deriving (Show)

instance Num FreeNum where
  fromInteger = FromInteger
  negate = Negate
  (-) = Subtract
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"

instance Fractional FreeNum where
  fromRational = FromRational
  recip = error "recip: not implemented"

main = do
  print (-123 :: FreeNum)
  print (-1.5 :: FreeNum)
  print (let x = 5 in -x :: FreeNum)
  print (5-1 :: FreeNum)  -- unlike NegativeLiterals, we parse it as (5 - 1), not (5 (-1))
  print (-0 :: FreeNum)
  print (-0.0 :: FreeNum)
  print (-0o10 :: FreeNum)
  print (-0x10 :: FreeNum)
