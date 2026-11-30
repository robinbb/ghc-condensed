{-# LANGUAGE TemplateHaskell #-}
module T5971 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Control.Monad (Monad((>>=)))

import Language.Haskell.TH

_ = $(newName "x" >>= varE)
