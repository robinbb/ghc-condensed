{-# LANGUAGE TemplateHaskell #-}
module T15518 where

import Prelude

$([d| f :: Bool -> ()
      f = \case True  -> ()
                False -> ()
    |])
