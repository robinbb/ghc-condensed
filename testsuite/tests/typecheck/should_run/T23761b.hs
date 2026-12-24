{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE UndecidableSuperClasses #-}

module Main where

import Prelude (fromInteger)

import Data.List (map)
import Data.Tuple (fst)
import Data.String (String)
import System.IO (IO, print)

import GHC.Exts (withDict)
import GHC.Stack (CallStack, HasCallStack, SrcLoc(SrcLoc), callStack, fromCallSiteList, getCallStack)

class    c => IdCt c
instance c => IdCt c

type CS = IdCt HasCallStack

names :: CS => [String]
names = map fst (getCallStack callStack)

stack :: String -> CallStack
stack n = fromCallSiteList [(n, SrcLoc "p" "M" "f" 1 1 1 1)]

with_seven_in :: CS => (CS => r) -> r
with_seven_in x = withDict @HasCallStack (stack "seven") x

test :: [String]
test = withDict @HasCallStack (stack "three") (with_seven_in names)

main :: IO ()
main = print test
  -- the "seven" stack bound in 'with_seven_in' should shadow the outer "three"
