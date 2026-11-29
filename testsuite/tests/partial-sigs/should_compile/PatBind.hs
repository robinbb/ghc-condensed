{-# LANGUAGE PartialTypeSignatures #-}
module PatBind where

import Data.Maybe (Maybe(Just))
import Data.Function (id)

foo :: _
Just foo = Just id
