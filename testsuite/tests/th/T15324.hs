{-# LANGUAGE TemplateHaskell #-}
module T15324 where

import Text.Show (Show)
import Prelude (undefined)

$([d| f :: forall a. (Show a => a) -> a
      f _ = undefined
    |])
