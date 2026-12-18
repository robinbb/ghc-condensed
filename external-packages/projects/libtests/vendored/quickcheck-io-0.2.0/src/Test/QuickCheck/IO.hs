{-# LANGUAGE CPP #-}
{-# OPTIONS_GHC -Wno-orphans #-}
module Test.QuickCheck.IO where

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))

import qualified Control.Exception as E
import           Test.HUnit.Lang
import           Test.QuickCheck.Property

instance Testable Assertion where
  property = propertyIO

propertyIO :: Assertion -> Property
propertyIO action = ioProperty $ do
  (action >> return succeeded) `E.catch` \ e ->
    return failed {theException = Just (E.toException e), reason = formatAssertion e}
  where
    formatAssertion e = case e of
      HUnitFailure _ err ->
        formatFailureReason err
