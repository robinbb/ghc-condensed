{-# LANGUAGE ImplicitParams #-}

module T11405 where

import Prelude (undefined)

import GHC.Exts
import GHC.Stack

x :: forall (v :: RuntimeRep) (a :: TYPE v). (?callStack :: CallStack) => a
x = undefined
