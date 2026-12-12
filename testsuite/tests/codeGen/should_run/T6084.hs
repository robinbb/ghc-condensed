{-# LANGUAGE MagicHash, BangPatterns #-}
module Main where

import Control.Monad ((>>))

import Data.List (length, (++))
import Data.String (String)
import System.IO (putStrLn)

import GHC.Exts
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

{-# NOINLINE f #-}
f :: (Int# -> Float# -> Double# -> String) -> String
f g = g 3# 4.0# 6.9## ++ " World!"

{-# NOINLINE p #-}
p :: Int# -> Float# -> Double# -> String
p i j k = "Hello"

{-# NOINLINE q #-}
q :: Int# -> Int# -> Float# -> Double# -> String
q _ i j k = "Hello"

{-# NOINLINE r #-}
r :: Int# -> Float# -> Double# -> String
r i = let !(I# z) = length [I# 1# .. I# i] in \j k -> p z j k
  -- ghc won't eta-expand around the length, because it has unknown cost

main = do
  putStrLn (f p)    -- fast call
  putStrLn (f r)    -- slow call: function but wrong arity
  let g = maybe (error "last: empty list") NE.last (NE.nonEmpty [q 1#])
  putStrLn (f g)    -- slow call: thunk

