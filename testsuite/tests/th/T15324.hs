{-# LANGUAGE TemplateHaskell #-}
module T15324 where

import Prelude

$([d| f :: forall a. (Show a => a) -> a
      f _ = undefined
    |])
