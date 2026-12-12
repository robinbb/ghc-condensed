module HUnitTestExtended (extendedTests) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

import Test.HUnit
import HUnitTestBase

extendedTests :: Test
extendedTests = test [
    "div by 0" ~:
        expectError "divide by zero" (TestCase ((3 `div` 0 :: Integer) `seq` return ())),

    "list ref out of bounds" ~:
        expectUnspecifiedError (TestCase ([1 .. 4 :: Integer] !! 10 `seq` return ())),

     "error" ~:
        expectUnspecifiedError (TestCase (error "error")),

    "tail []" ~:
        expectUnspecifiedError (TestCase ((maybe (error "tail: empty list") NE.tail . NE.nonEmpty) [] `seq` return ()))
    ]
