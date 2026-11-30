{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE MagicHash #-}

import Prelude (fromInteger)
import Data.Bool (otherwise)
import Data.Function (($))
import Control.Monad (Monad(return, (>>=)))
import Data.Ord (Ord((>)))
import System.IO (print)
import Prelude (undefined, userError)
import Control.Exception
import GHC.Exts
import GHC.IO

-- | An "unboxed" IO action that throws a precise exception that isn't inlined.
throws :: State# RealWorld -> State# RealWorld
throws s = case raiseIO# (toException (userError "What")) s of (# s', _ #) -> s'
{-# NOINLINE throws #-}

{-# NOINLINE f #-}
f :: Int -> Int -> IO Int
-- à la #13380
f x y | x>0       = IO $ \s -> case throws s of s' -> unIO (return 0) s'
      | y>0       = return 1
      | otherwise = return 2

main = f 2 undefined >>= print
