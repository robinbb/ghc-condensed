-- Don't warn about specialization failures for class ops.

{-# OPTIONS_GHC -O -Wall-missed-specialisations #-}
module T19586 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Char (Char)
import Data.Function (($), (.))
import Data.Enum (Enum(succ))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Num((-)))

type MyConstraint a b = (Show a, Enum b, Show b)

foo :: MyConstraint a b => Int -> a -> b -> (String, String)
foo 0 x y = (show x, show . succ $ y)
foo n x y = foo (n-1) x y


bar :: Int -> Char -> (String, String)
bar x y = foo x x y
