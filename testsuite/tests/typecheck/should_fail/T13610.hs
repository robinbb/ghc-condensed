{-# LANGUAGE MagicHash #-}

module T13610 where

import Prelude

import GHC.Exts
import GHC.Types

main = do
    let double = 0.42 :: Double
    IO (\s -> mkWeakNoFinalizer# double () s)
