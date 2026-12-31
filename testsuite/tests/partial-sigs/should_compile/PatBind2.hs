{-# LANGUAGE PartialTypeSignatures #-}
module PatBind2 where

import Prelude

foo :: Bool -> _
Just foo = Just id
