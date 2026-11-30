
module T11514 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)
import Prelude (undefined)

foo :: forall a. (Show a => a -> a) -> ()
foo = undefined
