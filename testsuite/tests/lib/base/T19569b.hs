-- This program is meant to compare the bracketing produced by the
-- actual implementation of (^) with the bracketing in the RHS of its
-- rewrite rules for known small powers, and complains if they disagree.

{-# OPTIONS_GHC -O #-}

module Main where

import Data.Function (($))
import Data.Eq (Eq((/=)))
import Data.Int (Int)
import Data.Word (Word)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Integer, Integral, Num(fromInteger, (*), (+), abs, signum, negate), (^))
import Prelude (error)

import Control.Monad
import Data.Typeable
import Numeric.Natural
import Text.Printf

data MulTree = X | FromInteger Integer | Mul MulTree MulTree
  deriving (Eq, Show)

instance Num MulTree where
  fromInteger = FromInteger
  (*) = Mul
  (+) = error "+: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  negate = error "negate: not implemented"

opaquePow :: (Num a, Integral b) => a -> b -> a
{-# NOINLINE opaquePow #-}
opaquePow k e = k ^ e

checkRules
  :: forall expTy. (Integral expTy, Show expTy, Typeable expTy)
  => expTy -> IO ()
{-# INLINE checkRules #-}
checkRules _ = let
  checkOne :: expTy -> IO ()
  {-# INLINE checkOne #-}
  checkOne e = when (X ^ e /= opaquePow X e) (reportProblem (X ^ e) e)
  reportProblem :: MulTree -> expTy -> IO ()
  reportProblem wrongVal e = do
    printf "Problem with exponent (%s :: %s)\n" (show e) (show $ typeOf e)
    printf "  Expected: %s\n" (show $ opaquePow X e)
    printf "  Actual:   %s\n" (show wrongVal)
  in  do
  checkOne 0
  checkOne 1
  checkOne 2
  checkOne 3
  checkOne 4
  checkOne 5
  checkOne 6
  checkOne 7
  checkOne 8
  checkOne 9
  checkOne 10

main :: IO ()
main = do
  checkRules (0 :: Integer)
  checkRules (0 :: Natural)
  checkRules (0 :: Int)
  checkRules (0 :: Word)
