{-# OPTIONS_GHC -XStandaloneDeriving #-}

-- Test #2394

module Foo where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Text.Show (Show)

import Data.Data(Data)

deriving instance (Data a,Data b) => Data (a->b)
