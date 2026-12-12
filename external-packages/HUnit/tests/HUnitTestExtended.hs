module HUnitTestExtended (extendedTests) where

import Prelude (fromInteger, maybe)

import Data.List ((!!))
import Control.Monad (Monad(return))
import Prelude (Integer, Integral(div), error, seq)

import Test.HUnit
import HUnitTestBase
import qualified Data.List.NonEmpty as NE

extendedTests :: Test
extendedTests = test [
    "div by 0" ~:
        expectError "divide by zero" (TestCase ((3 `div` 0 :: Integer) `seq` return ())),

    "list ref out of bounds" ~:
        expectUnspecifiedError (TestCase ([1 .. 4 :: Integer] !! 10 `seq` return ())),

     "error" ~:
        expectUnspecifiedError (TestCase (error "error")),

    "tail []" ~:
        expectUnspecifiedError (TestCase (maybe (error "tail: empty list") NE.tail (NE.nonEmpty []) `seq` return ()))
    ]
