{-# LANGUAGE PartialTypeSignatures #-}

module T11016 where

import GHC.Stack (CallStack, HasCallStack, callStack)

f1 :: (HasCallStack, _) => CallStack
f1 = callStack

f2 :: HasCallStack => _
f2 = callStack
