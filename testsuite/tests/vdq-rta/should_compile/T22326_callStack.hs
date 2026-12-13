{-# LANGUAGE RequiredTypeArguments #-}

module T22326_callStack where

import Data.Kind (Type)
import GHC.Stack

f :: forall (a :: Type) -> a -> CallStack
f (type _) _ = callStack