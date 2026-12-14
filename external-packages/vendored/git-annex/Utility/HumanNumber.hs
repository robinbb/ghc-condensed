{- numbers for humans
 -
 - Copyright 2012-2021 Joey Hess <id@joeyh.name>
 -
 - License: BSD-2-clause
 -}

module Utility.HumanNumber (showImprecise) where

import Prelude (fromInteger)

import Data.List (dropWhile, length, replicate, reverse, (++))
import Data.Bool (otherwise, (||))
import Data.Function (($), (.))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Integer, Num((*), (+), (-)),
                RealFrac(properFraction, round), (^))

{- Displays a fractional value as a string with a limited number
 - of decimal digits. -}
showImprecise :: RealFrac a => Int -> a -> String
showImprecise precision n
        | precision == 0 || remainder' == 0 = show (round n :: Integer)
        | otherwise = show int' ++ "." ++ striptrailing0s (pad0s $ show remainder')
  where
        int :: Integer
        (int, frac) = properFraction n
        remainder = round (frac * 10 ^ precision) :: Integer
        (int', remainder')
                -- carry the 1
                | remainder == 10 ^ precision = (int + 1, 0)
                | otherwise = (int, remainder)
        pad0s s = replicate (precision - length s) '0' ++ s
        striptrailing0s = reverse . dropWhile (== '0') . reverse
