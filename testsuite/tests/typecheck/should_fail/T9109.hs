{-# LANGUAGE GADTs #-}

module T9109 where

import Data.Bool (Bool(True))

data G a where
  GBool :: G Bool

foo GBool = True
