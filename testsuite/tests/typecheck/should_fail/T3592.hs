
module T3592 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.String (String)
import Text.Show (Show(show))

type T a = Show a => a

f :: T a -> String
f = show

g :: T a -> String
g x = show x

