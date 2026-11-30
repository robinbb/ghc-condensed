module Main where

import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (and, map)
import Data.Maybe (Maybe, maybe)
import Data.Bool (Bool, (&&))
import Data.Function (id, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)))
import Control.Applicative (Applicative(liftA2, pure, (<*>)))
import Data.Traversable (Traversable(sequenceA))
import Data.Eq (Eq((==)))
import Data.Ord (Ord(compare), Ordering)
import Data.Bounded (Bounded(maxBound, minBound))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Num((+), (-)), type (~))

import Brick (Widget, simpleMain, (<+>), str, withBorderStyle, joinBorders)
import Brick.Widgets.Center (center)
import Brick.Widgets.Border (borderWithLabel, vBorder)
import Brick.Widgets.Border.Style (unicode)

ui :: Widget ()
ui =
    joinBorders $
    withBorderStyle unicode $
    borderWithLabel (str "Hello!") $
    (center (str "Left") <+> vBorder <+> center (str "Right"))

main :: IO ()
main = simpleMain ui
