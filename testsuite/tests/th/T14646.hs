{-# LANGUAGE TemplateHaskell #-}
module T14646 where

import Prelude

$([d| f :: (forall a. a) -> Int
      f _ = undefined |])
