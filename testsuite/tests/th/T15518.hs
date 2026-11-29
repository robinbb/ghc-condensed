{-# LANGUAGE TemplateHaskell #-}
module T15518 where

import Data.Bool (Bool(False, True))

$([d| f :: Bool -> ()
      f = \case True  -> ()
                False -> ()
    |])
