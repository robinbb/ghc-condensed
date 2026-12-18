{-# LANGUAGE CPP #-}
-- |
-- Experimental combinators, that may become part of the main distribution, if
-- they turn out to be useful for a wider audience.
module Test.Hspec.Expectations.Contrib (
-- * Predicates
-- | (useful in combination with `shouldSatisfy`)
  isLeft
, isRight

-- * Annotating expectations
, annotate
) where

import Data.List (null, (++))
import Data.Maybe (Maybe(Just), maybe)
import Data.Bool (otherwise)
import Data.Function (($), (.))
import Data.String (String)
import System.IO (IO)

import Control.Exception
import Test.HUnit.Lang (HUnitFailure(..), FailureReason(..))

import Data.Either

-- |
-- If you have a test case that has multiple assertions, you can use the
-- 'annotate' function to provide a string message that will be attached to
-- the 'Expectation'.
--
-- @
-- describe "annotate" $ do
--   it "adds the message" $ do
--     annotate "obvious falsehood" $ do
--       True `shouldBe` False
--
-- ========>
--
-- 1) annotate, adds the message
--       obvious falsehood
--       expected: False
--        but got: True
-- @
--
-- @since 0.8.3
annotate :: String -> IO a -> IO a
annotate message = handle $ \ (HUnitFailure loc reason) -> throwIO . HUnitFailure loc $ case reason of
  Reason err -> Reason $ addMessage err
  ExpectedButGot err expected got -> ExpectedButGot (Just $ maybe message addMessage err) expected got
  where
    addMessage err
      | null err = message
      | otherwise = message ++ "\n" ++ err
