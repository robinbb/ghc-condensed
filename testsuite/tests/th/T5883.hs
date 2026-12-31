{-# LANGUAGE TemplateHaskell #-}
module T5883 where

import Prelude

$( [d|
        data Unit = Unit
        instance Show Unit where
          show _ = ""
          {-# INLINE show #-}
  |])
