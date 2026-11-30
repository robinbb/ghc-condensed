{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE ImplicitParams #-}

module Main where

import Control.Monad ((>>))

import Data.List (map, unlines)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import GHC.Stack (HasCallStack, CallStack, SrcLoc(srcLocStartLine, srcLocStartCol), callStack, getCallStack)

main :: IO ()
main =
  let ?myImplicitParam = ()
   in run action

type MyConstraints = (HasCallStack, ?myImplicitParam :: ())

action :: MyConstraints => IO ()
action = run $ pure ()

-- | Print the current call stack and then run an action.
run ::
  MyConstraints =>
  IO a ->
  IO a
run action = do
  let prettyCallStack = unlines $ map prettyCallStackEntry $ getCallStack callStack
      prettyCallStackEntry (name, loc) =
        name
        <> ", called at "
        <> show (srcLocStartLine loc)
        <> ":"
        <> show (srcLocStartCol loc)
  putStrLn "============================================================"
  putStrLn prettyCallStack
  action
