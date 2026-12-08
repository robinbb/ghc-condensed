{-# LANGUAGE BangPatterns, TypeApplications, UnboxedTuples, MagicHash,
             UnboxedSums #-}
{-# OPTIONS_GHC -Wno-unused-binds -Wno-unbanged-strict-patterns #-}

module Main where

import Control.Monad ((>>), (>>=))

import Data.Either (Either(Left, Right))
import Data.Function (($))
import Data.Bool (not)
import System.IO (IO, putStrLn)
import Prelude (Num, undefined)
import Prelude (error)

import Control.Exception
import GHC.Exts

-- This stress-tests the semantics of strict patterns.

ok :: a -> IO ()
ok x = do
  evaluate x
  putStrLn "Evaluation successful."

bad :: a -> IO ()
bad x = do
  r <- try @SomeException $ evaluate x
  case r of
    Left _  -> putStrLn "Exception thrown as expected."
    Right _ -> putStrLn "Exception not thrown when expected."

-- OK
a = True
  where _x :: Num a => a
        !_x = undefined   -- x is a function. Should be OK.

-- should fail
b = True
  where _x :: a
        !_x = undefined

-- bad
d = True
  where I# _x = undefined

-- OK
e = True
  where _ = undefined :: Int#

-- bad
f = True
  where _x = undefined :: Int#

-- OK
h = True
  where (# _x #) = undefined

-- bad
i = True
  where (# _x #) = undefined :: (# Int# #)

-- bad
j = True
  where !() = case not True of { True -> (); _ -> error "j: unexpected value" }

-- bad
m = True
  where !() = case 4# +# 0# of { 3# -> (); _ -> error "m: unexpected value" }

-- bad
n = True
  where _x = undefined :: (# () #)

-- OK
o = True
  where (# _x #) = undefined :: (# () #)

-- bad
q = True
  where (# _x | #) = mkRight True :: (# Int# | Bool #)

-- OK
r = True
  where _x = case mkRightAny True of { (# _x | #) -> _x; _ -> error "r: unexpected value" } -- generalised, so lazy

-- bad
s = True
  where !(# _x #) = undefined

mkRight :: Bool -> (# Int# | Bool #)
mkRight b = (# | b #)

mkRightAny :: Bool -> (# a | Bool #)
mkRightAny b = (# | b #)

main :: IO ()
main = do
  ok a
  bad b
  bad d
  ok e
  bad f
  ok h
  bad i
  bad j
  bad m
  bad n
  ok o
  bad q
  ok r
  bad s
