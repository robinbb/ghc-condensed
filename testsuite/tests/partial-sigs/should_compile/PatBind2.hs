{-# LANGUAGE PartialTypeSignatures #-}
module PatBind2 where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool)
import Data.Function (id)

foo :: Bool -> _
Just foo = Just id
