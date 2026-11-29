{-# LANGUAGE TemplateHaskell #-}
module T14646 where

import Data.Int (Int)
import Prelude (undefined)

$([d| f :: (forall a. a) -> Int
      f _ = undefined |])
