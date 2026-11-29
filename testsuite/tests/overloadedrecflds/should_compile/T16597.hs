module T16597 where

import Data.Function ((.))
import Text.Show (Show(show))

import T16597a (distinct)

showDistinct = show . distinct
