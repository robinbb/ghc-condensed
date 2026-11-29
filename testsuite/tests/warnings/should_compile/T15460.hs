{-# LANGUAGE MagicHash #-}
module T15460 where

import System.IO (IO, print)

import GHC.Int

main :: IO ()
main = do
   let x = I# (0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff#)
   print x
