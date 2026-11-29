{-# LANGUAGE GADTs #-}
module T6025a (Other (..)) where

import Data.Bool (Bool(False, True))

data Other a where
  OTrue :: Other True
  OFalse :: Other False
