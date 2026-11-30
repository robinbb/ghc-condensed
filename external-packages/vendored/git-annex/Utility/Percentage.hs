{- percentages
 -
 - Copyright 2012 Joey Hess <id@joeyh.name>
 -
 - License: BSD-2-clause
 -}

module Utility.Percentage (
	Percentage,
	percentage,
	showPercentage
) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, negate)

import Data.List ((++))
import Data.Function (($))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Double, Fractional(fromRational), Integer, Num((*)))

import Data.Ratio

import Utility.HumanNumber

newtype Percentage = Percentage (Ratio Integer)

instance Show Percentage where
	show = showPercentage 0

{- Normally the big number comes first. But 110% is allowed if desired. :) -}
percentage :: Integer -> Integer -> Percentage
percentage 0 _ = Percentage 0
percentage full have = Percentage $ have * 100 % full

{- Pretty-print a Percentage, with a specified level of precision. -}
showPercentage :: Int -> Percentage -> String
showPercentage precision (Percentage p) = v ++ "%"
  where
	v = showImprecise precision n
	n = fromRational p :: Double
