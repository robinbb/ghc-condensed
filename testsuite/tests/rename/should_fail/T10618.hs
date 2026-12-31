module T10618 where

import Prelude

import Prelude ((<>), (<$>), (<*>))  -- in scope on purpose: the suggestions below are about them

foo = Just $ Nothing <|> Nothing
