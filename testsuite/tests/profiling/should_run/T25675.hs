{-# LANGUAGE ImplicitParams #-}

module Main where

import Data.Tuple (snd)
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (error)

import Data.Maybe
import Debug.Trace
import GHC.IsList
import GHC.Stack

hd (c:cs) = c
hd [] = error "urk"

what :: (HasCallStack) => Int
what =
  let cs = getCallStack callStack
   in srcLocStartCol (snd (hd cs))

main :: IO ()
main =
  let ?callStack = fromList []
   in print (what, what)
