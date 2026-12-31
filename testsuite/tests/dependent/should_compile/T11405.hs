module T11405 where

import Prelude

import GHC.Exts
import GHC.Stack

x :: forall (v :: RuntimeRep) (a :: TYPE v). HasCallStack => a
x = undefined
