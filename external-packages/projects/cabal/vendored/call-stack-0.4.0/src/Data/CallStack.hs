{-# LANGUAGE CPP #-}
{-# LANGUAGE ImplicitParams #-}

{-# LANGUAGE ConstraintKinds #-}
#define HasCallStack_ HasCallStack =>

module Data.CallStack (
  HasCallStack,
  CallStack
, SrcLoc(..)
, callStack
, callSite
) where

import Prelude (fromInteger)

import Data.List (drop, reverse)
import Data.Function (id, ($))
import Data.String (String)

import Data.Maybe
import Data.SrcLoc

#ifdef WINDOWS
import System.FilePath
#endif

import qualified GHC.Stack as GHC

import           GHC.Stack (HasCallStack)

type CallStack = [(String, SrcLoc)]

callStack :: HasCallStack_ CallStack
callStack = workaroundForIssue19236 $
  drop 1 $ GHC.getCallStack GHC.callStack

callSite :: HasCallStack_ Maybe (String, SrcLoc)
callSite = listToMaybe (reverse callStack)

workaroundForIssue19236 :: CallStack -> CallStack -- https://gitlab.haskell.org/ghc/ghc/-/issues/19236
workaroundForIssue19236 =
#ifdef WINDOWS
  map (fmap fixSrcLoc)
  where
    fixSrcLoc :: SrcLoc -> SrcLoc
    fixSrcLoc loc = loc { srcLocFile = fixPath $ srcLocFile loc }

    fixPath :: FilePath -> FilePath
    fixPath =
      joinPath . splitDirectories
#else
  id
#endif
