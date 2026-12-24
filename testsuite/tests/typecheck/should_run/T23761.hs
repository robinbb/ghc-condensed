module Main where

import Prelude (fromInteger)

import Data.List (map)
import Data.Tuple (fst)
import Data.String (String)
import System.IO (IO, print)

import Data.Kind ( Constraint )
import GHC.Exts (withDict)
import GHC.Stack (CallStack, HasCallStack, SrcLoc(SrcLoc), callStack, fromCallSiteList, getCallStack)

type CS =
  ( HasCallStack
  , ( () :: Constraint) -- Comment this out and main used the outer stack on GHC 9.8
  )

names :: CS => [String]
names = map fst (getCallStack callStack)

stack :: String -> CallStack
stack n = fromCallSiteList [(n, SrcLoc "p" "M" "f" 1 1 1 1)]

with_seven_in :: CS => (CS => r) -> r
with_seven_in x = withDict @HasCallStack (stack "seven") x

main :: IO ()
main = print (withDict @HasCallStack (stack "three") (with_seven_in names))
  -- the "seven" stack bound in 'with_seven_in' should shadow the outer "three"
