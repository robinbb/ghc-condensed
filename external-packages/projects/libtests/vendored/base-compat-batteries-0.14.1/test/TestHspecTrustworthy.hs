{-# LANGUAGE Trustworthy #-}
-- | Reexports "Test.Hspec" from a @Trustworthy@ module.
module TestHspecTrustworthy (module Test.Hspec) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Hspec
