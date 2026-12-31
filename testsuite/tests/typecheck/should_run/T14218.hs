{-# LANGUAGE ConstraintKinds #-}       -- For 'C'
 -- For nullary 'Trivial' class
module Main where

import Prelude

import qualified GHC.Stack as Ghc

class Trivial where
instance Trivial where

type C = (Ghc.HasCallStack, Trivial)

-- | Print the functions on the call stack.
callStack :: C => IO ()
callStack = print $ map fst (Ghc.getCallStack Ghc.callStack)

f :: C => a -> IO ()
f _ = callStack

main = do { f "ugh"
            -- Should print @["callStack", "f"]@.
          }
