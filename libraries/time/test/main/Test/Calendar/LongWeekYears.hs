module Test.Calendar.LongWeekYears (
    longWeekYears,
) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (map, unlines, unwords, (++))
import Data.Bool (Bool(False, True))
import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Integer)

import Data.Time.Calendar
import Data.Time.Calendar.WeekDate
import Test.Calendar.LongWeekYearsRef
import Test.Tasty
import Test.Tasty.HUnit

longYear :: Integer -> Bool
longYear year =
    case toWeekDate (fromGregorian year 12 31) of
        (_, 53, _) -> True
        _ -> False

showLongYear :: Integer -> String
showLongYear year =
    unwords
        [ show year ++ ":"
        , ( if isLeapYear year
                then "L"
                else " "
          )
            ++ ( if longYear year
                    then "*"
                    else " "
               )
        ]

longWeekYears :: TestTree
longWeekYears = testCase "longWeekYears" $ assertEqual "" longWeekYearsRef $ unlines $ map showLongYear [1901 .. 2050]
