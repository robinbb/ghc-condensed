{-# LANGUAGE PartialTypeSignatures #-}
module T11107 where

import Prelude

e :: Int `_` Bool
e = Left 0