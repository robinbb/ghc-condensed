{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE TypeFamilies #-}

module Test.BuiltinOverride (main) where

import Control.Monad (void, (>>), (>>=))
import Prelude (fromInteger)

import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Data.Monoid (Monoid(mempty))
import Prelude (Num((+)))

import Control.Concurrent
import Development.Shake
import Development.Shake.Classes
import Development.Shake.Rule
import Test.Type

newtype Key = Key Int
  deriving (Show, Eq, Hashable, Binary, NFData, Typeable)

type instance RuleResult Key = ()

main sleep = do
  store <- newEmptyMVar

  testBuild (test store) (setRules store) sleep

setRules resultsStore = do
  addBuiltinRule noLint noIdentity $ \(Key n) _ _ -> do
    liftIO $ putMVar resultsStore n
    pure $ RunResult ChangedRecomputeDiff mempty ()
  addBuiltinRule noLint noIdentity $ \(Key n) _ _ -> do
    liftIO $ putMVar resultsStore (n + 1)
    pure $ RunResult ChangedRecomputeDiff mempty ()
  action $ apply1 $ Key 1

test store build = do
  void (build ["--allow-redefine-rules"])

  res <- takeMVar store
  assertBool (res == 2) "Rule was not overridden"

  assertException ["rule defined twice"] $ build ["--quiet"]
