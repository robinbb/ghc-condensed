module Main where

import Prelude

import GHC.Exts (withDict)
import GHC.IsList
import GHC.Stack

hd (c:_) = c
hd [] = error "urk"

what :: (HasCallStack) => Int
what =
  let cs = getCallStack callStack
   in srcLocStartCol (snd (hd cs))

main :: IO ()
main =
  withDict @HasCallStack (fromList [])
    (print (what, what))
