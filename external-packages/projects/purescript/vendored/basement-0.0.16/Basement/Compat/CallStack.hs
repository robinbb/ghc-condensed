{-# LANGUAGE CPP #-}
{-# LANGUAGE ConstraintKinds #-}
module Basement.Compat.CallStack
    ( HasCallStack
    ) where


import GHC.Stack (HasCallStack)

