-- A tight infix or prefix `.` is read as record field selection under
-- OverloadedRecordDot and is an error without it; composition takes spaces.
module OpWsDot where

import Prelude

tight :: Int -> Int
tight = negate.abs

prefix :: [Int -> Int]
prefix = map (.abs) [negate, succ]

loose :: Int -> Int
loose = negate . abs
