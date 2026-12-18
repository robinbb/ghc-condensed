{-# LANGUAGE CPP #-}
module CastFloat (
    castDoubleToWord64,
    castWord64ToDouble,
    castFloatTests,
) where

import Prelude (fromInteger, fromRational)

import Data.Function (($))

import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (testCase, (@?=))
import Test.Tasty.QuickCheck (testProperty, (===))

import Types (UniformWord64 (..))

import GHC.Float (castDoubleToWord64, castWord64ToDouble)

castFloatTests :: TestTree
castFloatTests = testGroup "castDoubleToWord64"
    [ testCase "5e-324" $ castDoubleToWord64 5e-324 @?= 1
    , testProperty "roundtrip1" $ \d       -> castWord64ToDouble (castDoubleToWord64 d) === d
    , testProperty "roundtrip2" $ \(U64 w) -> castDoubleToWord64 (castWord64ToDouble w) === w
    ]
