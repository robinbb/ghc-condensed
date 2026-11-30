module T10618 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Prelude ((<>), (<$>), (<*>))  -- in scope on purpose: the suggestions below are about them

foo = Just $ Nothing <|> Nothing
