{-# LANGUAGE TemplateHaskell #-}
module T5883 where

import Text.Show (Show(show))

$( [d|
        data Unit = Unit
        instance Show Unit where
          show _ = ""
          {-# INLINE show #-}
  |])
