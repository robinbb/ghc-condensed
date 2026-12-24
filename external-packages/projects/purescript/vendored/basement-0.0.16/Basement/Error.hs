{-# LANGUAGE MagicHash #-}
{-# LANGUAGE CPP #-}
module Basement.Error
    ( error
    ) where

import           GHC.Prim
import           Basement.UTF8.Base
import           Basement.Compat.CallStack


import           GHC.Types (RuntimeRep)
import           GHC.Exception (errorCallWithCallStackException)
import           GHC.Stack (emptyCallStack)

-- | stop execution and displays an error message
error :: forall (r :: RuntimeRep) . forall (a :: TYPE r) . HasCallStack => String -> a
error s = raise# (errorCallWithCallStackException (sToList s) emptyCallStack)

